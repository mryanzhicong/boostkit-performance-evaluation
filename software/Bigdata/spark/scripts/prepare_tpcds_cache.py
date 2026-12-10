#!/usr/bin/env python3
"""Materialise one TPC-DS dataset cache that every later run can reuse.

Web-hosted runs spent about twelve hours in ``tpcds-setup.sh`` (dsdgen plus the
Hive text-to-ORC conversion).  The cache moves both products onto the host::

    <cache>/sf100/manifest.json
    <cache>/sf100/text/<table>/*.dat
    <cache>/sf100/orc/<table>/*.orc

``runtime.py`` rebuilds ``tpcds_bin_partitioned_decimal_orc_<SF>`` as external
tables over the ORC files when ``PERF_TPCDS_CACHE`` points at a valid cache,
so generation is skipped and the same data is measured every run.

The conversion reuses the kit's text DDL for the column definitions and runs a
single Spark session; row counts are written by the same session.
"""

from __future__ import annotations

import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import time
from pathlib import Path

TABLES = (
    "call_center", "catalog_page", "catalog_returns", "catalog_sales",
    "customer", "customer_address", "customer_demographics", "date_dim",
    "household_demographics", "income_band", "inventory", "item", "promotion",
    "reason", "ship_mode", "store", "store_returns", "store_sales",
    "time_dim", "warehouse", "web_page", "web_returns", "web_sales", "web_site",
)


def log(message: str) -> None:
    print(f"[tpcds-cache] {message}", flush=True)


def run(command, log_path: Path | None = None, env=None, timeout=None, cwd=None) -> str:
    rendered = " ".join(map(str, command))
    log(f"$ {rendered}")
    stream = log_path.open("a") if log_path else None
    try:
        proc = subprocess.run([str(c) for c in command], cwd=cwd, env=env,
                              stdout=stream or subprocess.PIPE, stderr=subprocess.STDOUT,
                              text=True, timeout=timeout)
    finally:
        if stream:
            stream.close()
    if proc.returncode:
        tail = ""
        if log_path and log_path.is_file():
            tail = log_path.read_text(errors="replace")[-1500:]
        raise SystemExit(f"command failed ({proc.returncode}): {rendered}\n{tail}")
    return proc.stdout or ""


def parse_ddl(path: Path) -> tuple[dict[str, str], dict[str, str]]:
    """Return each table's column list and text-table DDL with placeholders."""
    text = path.read_text()
    columns, statements = {}, {}
    for statement in re.split(r";\s*(?:\n|$)", text):
        match = re.search(r"create external table if not exists (\w+)\s*\(", statement, re.I)
        if not match:
            continue
        name = match.group(1)
        # The column list closes on a line of its own; the first ")" would stop
        # inside decimal(7,2) instead, so scan line by line.
        lines = statement.splitlines()
        header = next(index for index, line in enumerate(lines)
                      if re.match(r"\s*create external table if not exists", line, re.I))
        body = []
        for line in lines[header + 1:]:
            if line.strip().startswith(")"):
                break
            body.append(line)
        if not body:
            raise SystemExit(f"cannot parse column list of {name}")
        columns[name] = "\n".join(body).strip()
        statements[name] = statement.rstrip()
    return columns, statements


def organise_text(source: Path, text_root: Path, tables: list[str]) -> None:
    """Move a flat dsdgen output directory into per-table subdirectories."""
    for table in tables:
        destination = text_root / table
        if any(destination.glob("*.dat")):
            continue
        destination.mkdir(parents=True, exist_ok=True)
        for item in sorted(source.glob(f"{table}.dat*")):
            if item.is_file():
                shutil.move(str(item), str(destination / item.name))


def main() -> int:
    parser = argparse.ArgumentParser(description="materialise a TPC-DS cache")
    parser.add_argument("--scale", type=int, default=100)
    parser.add_argument("--cache", type=Path, required=True, help="cache root, e.g. /home/runner/tpcds-cache")
    parser.add_argument("--tools", type=Path, required=True, help="directory holding dsdgen and tpcds.idx")
    parser.add_argument("--ddl", type=Path, required=True, help="kit ddl-tpcds/text/alltables.sql")
    parser.add_argument("--spark", type=Path, required=True, help="Spark 3.5 home")
    parser.add_argument("--java", type=Path, required=True, help="JDK 17 home")
    parser.add_argument("--text-source", type=Path, help="existing flat directory of *.dat files")
    parser.add_argument("--driver-memory", default="32g")
    parser.add_argument("--shuffle-partitions", type=int, default=200)
    args = parser.parse_args()

    root = args.cache / f"sf{args.scale}"
    text_root = root / "text"
    orc_root = root / "orc"
    logs = root / "logs"
    logs.mkdir(parents=True, exist_ok=True)
    text_root.mkdir(parents=True, exist_ok=True)
    (root / "tmp").mkdir(parents=True, exist_ok=True)

    columns, statements = parse_ddl(args.ddl)
    missing = [table for table in TABLES if table not in columns or table not in statements]
    if missing:
        raise SystemExit(f"kit DDL lacks tables: {missing}")

    if args.text_source:
        log(f"reusing text files already under {args.text_source}")
        organise_text(args.text_source, text_root, list(TABLES))
    if not all(any((text_root / table).glob("*.dat")) for table in TABLES):
        log(f"running dsdgen for SF{args.scale} into {text_root}")
        # dsdgen opens tpcds.idx from its working directory.
        run([args.tools / "dsdgen", "-SCALE", str(args.scale), "-DIR", str(text_root), "-TERMINATE", "N"],
            logs / "dsdgen.log", timeout=12 * 3600, cwd=args.tools)
        organise_text(text_root, text_root, list(TABLES))
    empty = [table for table in TABLES if not any((text_root / table).glob("*.dat"))]
    if empty:
        raise SystemExit(f"no text files for {empty}")

    script = root / "convert.sql"
    lines = ["set hive.exec.dynamic.partition.mode=nonstrict;",
             "create database if not exists tpcds_cache_text;"]
    for table in TABLES:
        ddl = statements[table].replace("${DB}", "tpcds_cache_text")
        ddl = ddl.replace("${LOCATION}", f"file://{text_root}")
        # The kit relies on "use ${DB}" for qualification; qualify explicitly so
        # the converted database name cannot drift.
        ddl = re.sub(r"(?i)create external table if not exists\s+",
                     "create external table if not exists tpcds_cache_text.", ddl, count=1)
        lines.append(ddl + ";")
    lines.append("create database if not exists tpcds_cache_orc;")
    for table in TABLES:
        lines.append(f"create table tpcds_cache_orc.{table} using orc "
                     f"location 'file://{orc_root / table}' as select * from tpcds_cache_text.{table};")
    for table in TABLES:
        lines.append(f"insert overwrite local directory '{root / 'tmp' / 'counts' / table}' "
                     f"row format delimited select count(*) from tpcds_cache_orc.{table};")
    script.write_text("\n".join(lines) + "\n")

    env = dict(os.environ, JAVA_HOME=str(args.java))
    log("converting text to ORC with Spark")
    run([args.spark / "bin/spark-sql", "--master", "local[*]",
         "--driver-memory", args.driver_memory,
         "--conf", f"spark.sql.shuffle.partitions={args.shuffle_partitions}",
         "--conf", "spark.sql.catalogImplementation=hive",
         "--conf", "spark.hadoop.fs.defaultFS=file:///",
         "--conf", f"spark.sql.warehouse.dir={root / 'tmp' / 'warehouse'}",
         "-f", script], logs / "convert.log", env=env, timeout=12 * 3600, cwd=root / "tmp")

    manifest = {
        "scale": args.scale,
        "created": time.strftime("%Y-%m-%dT%H:%M:%S%z"),
        "text": str(text_root),
        "orc": str(orc_root),
        "engine": {"spark": str(args.spark), "tool": "prepare_tpcds_cache.py"},
        "tables": {},
    }
    for table in TABLES:
        files = sorted((orc_root / table).glob("*.orc"))
        if not files:
            raise SystemExit(f"no ORC files for {table}")
        numbers = []
        for part in (root / "tmp" / "counts" / table).glob("part-*"):
            stripped = part.read_text(errors="replace").strip()
            if stripped.isdigit():
                numbers.append(int(stripped))
        rows = sum(numbers)
        if rows <= 0:
            raise SystemExit(f"cannot read row count for {table}")
        manifest["tables"][table] = {"columns": columns[table], "rows": rows, "files": len(files)}
        log(f"{table}: {rows} rows, {len(files)} ORC files")
    (root / "manifest.json").write_text(json.dumps(manifest, indent=2, sort_keys=True) + "\n")
    log(f"cache ready at {root}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
