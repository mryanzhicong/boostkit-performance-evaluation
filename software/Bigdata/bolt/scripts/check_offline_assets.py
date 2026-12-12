#!/usr/bin/env python3
"""Verify the read-only offline dependency trees before a pipeline run.

The pipeline prefers pre-downloaded packages and only falls back to the network;
on an offline runner every file in the manifest must already be staged. This
script checks existence and the pinned digest of each file and prints the exact
absolute path plus the expected digest for every missing or mismatching entry.

Both directories are inputs owned by the operator: this script never writes to
them. Run it on the runner, for example:

    python3 software/Bigdata/bolt/scripts/check_offline_assets.py
    python3 software/Bigdata/bolt/scripts/check_offline_assets.py --json

Exit codes: 0 = complete, 1 = missing/mismatching entries, 2 = bad arguments.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import platform
import re
import sys
from dataclasses import dataclass
from pathlib import Path

BOLT_PACKAGES = "/home/runner/software/bolt/packages"
SPARK_PACKAGES = "/home/runner/software/spark/packages"
APACHE = "https://archive.apache.org/dist/"
GITCODE = "https://gitcode.com/helloxteen_/OmniOperatorDebugAgent/releases/download/"
JDK = "https://github.com/AdoptOpenJDK/openjdk8-binaries/releases/download/jdk8u252-b09/"
LLVM = "https://github.com/llvm/llvm-project/releases/download/llvmorg-22.1.8/"
IANA = "https://ftp.iana.org/tz/releases/"
SHA256_NAME = re.compile(r"[0-9a-f]{64}")


@dataclass(frozen=True)
class Asset:
    """One pre-downloaded file; digest=None means "existence is enough"."""

    name: str
    algorithm: str | None
    digest: str | None
    archs: tuple[str, ...]
    url: str = ""
    note: str = ""


BOLT_ASSETS = (
    Asset("llvm/LLVM-22.1.8-Linux-ARM64.tar.xz", "sha256",
          "805efad2bb91cb4967fa569e0881d10c0f69c04461cf671cccbae19f547acc34",
          ("aarch64",), LLVM + "LLVM-22.1.8-Linux-ARM64.tar.xz", "Clang 22 toolchain"),
    Asset("llvm/LLVM-22.1.8-Linux-X64.tar.xz", "sha256",
          "df0e1ecf16caf3489a272a5eea4eec9b0d82878f6477fa309504f918a0006384",
          ("x86_64",), LLVM + "LLVM-22.1.8-Linux-X64.tar.xz", "Clang 22 toolchain"),
    # Apache Hadoop 3.2.0 omits libhdfs; Bolt reads HDFS through it. The file is
    # copied from here, or from /usr/lib64 after installing the openEuler RPM,
    # so a digest lock would also pin unrelated distribution rebuilds.
    Asset("native/libhdfs.so.0.0.0", None, None, ("aarch64", "x86_64"),
          "dnf install -y libhdfs", "JNI HDFS client (any verified build)"),
    Asset("bolt_arm.zip", "sha256",
          "5e960a81a86ed3fc365e5d518b2248fc97edff984f67dbad60972533fab4c349",
          ("aarch64",), GITCODE + "bolt/bolt_arm.zip", "Gluten/Bolt bundle"),
    Asset("bolt_x86.zip", "sha256",
          "9963daef76b8597236b1808c2fc19908f77484e924edcfe8c5df89764febd168",
          ("x86_64",), GITCODE + "bolt/bolt_x86.zip", "Gluten/Bolt bundle"),
    Asset("tzdata2025b.tar.gz", "sha256",
          "11810413345fc7805017e27ea9fa4885fd74cd61b2911711ad038f5d28d71474",
          ("aarch64", "x86_64"), IANA + "tzdata2025b.tar.gz", "IANA data"),
    Asset("tzcode2025b.tar.gz", "sha256",
          "05f8fedb3525ee70d49c87d3fae78a8a0dbae4fe87aa565c65cda9948ae135ec",
          ("aarch64", "x86_64"), IANA + "tzcode2025b.tar.gz", "IANA code"),
)

SPARK_ASSETS = (
    Asset("spark-3.5.2-bin-hadoop3.tgz", "sha512",
          "ae243483c2d07dc0feade02ac681956e9577e22935e32bb4ffca4fce02243682"
          "ca71dadeff9e6566153e132b0a71c518ded2dc58d08a124679843bffd3237539",
          ("aarch64", "x86_64"),
          APACHE + "spark/spark-3.5.2/spark-3.5.2-bin-hadoop3.tgz", "Spark 3.5.2"),
    Asset("hadoop-3.2.0.tar.gz", "sha256",
          "226b6cbdf769467250054b3abdf26df9f05fde44bbb82fe5d12d6993ea848f64",
          ("aarch64", "x86_64"),
          APACHE + "hadoop/common/hadoop-3.2.0/hadoop-3.2.0.tar.gz", "Hadoop 3.2.0"),
    Asset("apache-hive-3.1.0-bin.tar.gz", "sha256",
          "f90b5988d4d81dafa97fa3059cfbb89ac6c8c1015b34b20f1e72902ddbb9927e",
          ("aarch64", "x86_64"),
          APACHE + "hive/hive-3.1.0/apache-hive-3.1.0-bin.tar.gz", "Hive 3.1.0"),
    Asset("apache-tez-0.10.0-bin.tar.gz", "sha512",
          "bfdd65d031bf92b078237e6653c3a918eec18641981b17461c7d1faeefcfae9c"
          "84ab3bee64622bc15f1e5c647e292e3aa0df004fd6da2cf1f85caad91b94755e",
          ("aarch64", "x86_64"),
          APACHE + "tez/0.10.0/apache-tez-0.10.0-bin.tar.gz", "Tez 0.10.0"),
    Asset("zookeeper-3.4.6.tar.gz", "sha1",
          "2a9e53f5990dfe0965834a525fbcad226bf93474",
          ("aarch64", "x86_64"),
          APACHE + "zookeeper/zookeeper-3.4.6/zookeeper-3.4.6.tar.gz", "ZooKeeper 3.4.6"),
    Asset("mysql-connector-java-5.1.49.jar", "sha1",
          "cf76d2e4c9c3782a85c15c87bec5772b34ffd0e5",
          ("aarch64", "x86_64"),
          "https://repo.maven.apache.org/maven2/mysql/mysql-connector-java/5.1.49/"
          "mysql-connector-java-5.1.49.jar", "MySQL Connector/J 5.1.49"),
    Asset("OpenJDK8U-jdk_aarch64_linux_hotspot_8u252b09.tar.gz", "sha256",
          "536bf397d98174b376da9ed49d2f659d65c7310318d8211444f4b7ba7c15e453",
          ("aarch64",),
          JDK + "OpenJDK8U-jdk_aarch64_linux_hotspot_8u252b09.tar.gz", "JDK 8u252-b09"),
    Asset("OpenJDK8U-jdk_x64_linux_hotspot_8u252b09.tar.gz", "sha256",
          "2b59b5282ff32bce7abba8ad6b9fde34c15a98f949ad8ae43e789bbd78fc8862",
          ("x86_64",),
          JDK + "OpenJDK8U-jdk_x64_linux_hotspot_8u252b09.tar.gz", "JDK 8u252-b09"),
    Asset("hive-testbench-hdp3-arm.zip", "sha256",
          "11f5ea3a6a7d68fba7bca1543e1454109ced69bc134192da1d8d659e456c60de",
          ("aarch64",), GITCODE + "tpcds/hive-testbench-hdp3-arm.zip", "TPC-DS tooling"),
    Asset("hive-testbench-hdp3-x86.zip", "sha256",
          "7248c0f9d3d4dfe8435cd6e8137c2023ed8008dcf9bc2d55ff7f2427699b81ee",
          ("x86_64",), GITCODE + "tpcds/hive-testbench-hdp3-x86.zip", "TPC-DS tooling"),
)


def digest_of(path: Path, algorithm: str) -> str:
    hasher = hashlib.new(algorithm)
    with path.open("rb") as stream:
        for block in iter(lambda: stream.read(4 * 1024 * 1024), b""):
            hasher.update(block)
    return hasher.hexdigest()


def record_for(tree: str, asset: Asset, root: Path, arch: str) -> dict:
    record = {"tree": tree, "name": asset.name, "path": str(root / asset.name),
              "algorithm": asset.algorithm or "", "expected": asset.digest or "",
              "actual": "", "archs": list(asset.archs), "url": asset.url,
              "note": asset.note, "status": "ok", "detail": ""}
    if arch not in asset.archs:
        record.update(status="skipped", detail=f"not required for {arch}")
        return record
    path = Path(record["path"])
    if not path.exists():
        record.update(status="missing", detail="not staged")
        return record
    if not path.is_file():
        record.update(status="missing", detail="not a regular file")
        return record
    if asset.algorithm is None:
        record["detail"] = "existence only"
        return record
    try:
        actual = digest_of(path, asset.algorithm)
    except OSError as error:
        record.update(status="unreadable", detail=str(error))
        return record
    record["actual"] = actual
    if actual != asset.digest:
        record.update(status="mismatch", detail=f"{asset.algorithm} differs")
    return record


def conan_records(root: Path, arch: str) -> list[dict]:
    """conan-sources holds one archive per sha256; the name is the checksum."""
    base = {"tree": "bolt", "name": "conan-sources", "path": str(root / "conan-sources"),
            "algorithm": "sha256", "expected": "<sha256>", "actual": "",
            "archs": ["aarch64", "x86_64"], "url": "", "note": "Conan source archives",
            "status": "ok", "detail": ""}
    directory = Path(base["path"])
    if not directory.is_dir():
        base.update(status="missing", detail="directory is not staged")
        return [base]
    try:
        archives = [path for path in sorted(directory.iterdir())
                    if path.is_file() and not path.name.endswith(".dirty")]
    except OSError as error:
        base.update(status="unreadable", detail=str(error))
        return [base]
    if not archives:
        base.update(status="missing", detail="directory contains no source archives")
        return [base]
    base["detail"] = f"{len(archives)} source archives"
    records = [base]
    for path in archives:
        item = {"tree": "bolt", "name": f"conan-sources/{path.name}", "path": str(path),
                "algorithm": "sha256", "expected": path.name, "actual": "",
                "archs": ["aarch64", "x86_64"], "url": "", "note": "Conan source archive",
                "status": "ok", "detail": ""}
        if not SHA256_NAME.fullmatch(path.name):
            item.update(status="mismatch", detail="file name is not a sha256")
        else:
            try:
                actual = digest_of(path, "sha256")
            except OSError as error:
                item.update(status="unreadable", detail=str(error))
            else:
                item["actual"] = actual
                if actual != path.name:
                    item.update(status="mismatch", detail="sha256 differs")
        if item["status"] != "ok":
            records.append(item)
    return records


def detected_arch() -> str:
    machine = platform.machine().lower()
    return {"arm64": "aarch64", "aarch64": "aarch64",
            "x86_64": "x86_64", "amd64": "x86_64"}.get(machine, machine)


def fix_line(record: dict) -> str:
    """One line naming the exact destination and what the file must be."""
    if record["name"] == "conan-sources":
        return (f"stage Conan source archives under {record['path']} "
                "(one file per sha256, see README)")
    if record["algorithm"]:
        fix = (f"stage {record['tree']}/{record['name']} at {record['path']} "
               f"({record['algorithm']} {record['expected']})")
    else:
        fix = (f"stage {record['tree']}/{record['name']} at {record['path']} "
               f"(existence only; {record['note']})")
    if record["url"]:
        fix += f" from {record['url']}"
    return fix


def report_human(records: list[dict], arch: str, roots: dict) -> None:
    print(f"[deps] checking {arch} dependencies", flush=True)
    for tree, root in roots.items():
        print(f"[deps] {tree} packages  {root}", flush=True)
        for record in (r for r in records if r["tree"] == tree):
            marker = f"{record['status']:<9}"
            detail = ""
            expected = record["expected"]
            if record["algorithm"] and expected and expected != "<sha256>":
                detail = f" ({record['algorithm']} {expected[:12]}...)"
            elif record["detail"]:
                detail = f" ({record['detail']})"
            print(f"[deps]   {marker} {record['name']}{detail}", flush=True)
    problems = [r for r in records if r["status"] in ("missing", "mismatch", "unreadable")]
    counts = {status: sum(r["status"] == status for r in records)
              for status in ("ok", "skipped", "missing", "mismatch", "unreadable")}
    print(f"[deps] summary: {counts['ok']} ok, {counts['missing']} missing, "
          f"{counts['mismatch']} mismatch, {counts['unreadable']} unreadable, "
          f"{counts['skipped']} skipped", flush=True)
    if problems:
        for record in problems:
            print(f"[deps] fix: {fix_line(record)}", flush=True)
        print("[deps] offline run is not possible until the entries above are staged",
              file=sys.stderr, flush=True)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--arch", choices=("aarch64", "x86_64"), default=None,
                        help="target architecture (default: this machine)")
    parser.add_argument("--asset-dir", default=os.environ.get("PERF_ASSET_DIR", BOLT_PACKAGES),
                        help=f"Bolt dependency directory (default: {BOLT_PACKAGES})")
    parser.add_argument("--spark-packages", default=os.environ.get("PERF_SPARK_PACKAGES", SPARK_PACKAGES),
                        help=f"Spark shared dependency directory (default: {SPARK_PACKAGES})")
    parser.add_argument("--json", action="store_true", help="print machine-readable JSON only")
    args = parser.parse_args()

    arch = args.arch or detected_arch()
    if arch not in ("aarch64", "x86_64"):
        print(f"[deps] unsupported architecture: {arch}", file=sys.stderr)
        return 2

    bolt_root, spark_root = Path(args.asset_dir), Path(args.spark_packages)
    records = [record_for("bolt", asset, bolt_root, arch) for asset in BOLT_ASSETS]
    records += conan_records(bolt_root, arch)
    records += [record_for("spark", asset, spark_root, arch) for asset in SPARK_ASSETS]

    problems = [r for r in records if r["status"] in ("missing", "mismatch", "unreadable")]
    if args.json:
        print(json.dumps({"arch": arch, "ok": not problems,
                          "directories": {"bolt": str(bolt_root), "spark": str(spark_root)},
                          "problems": len(problems), "items": records},
                         indent=2, ensure_ascii=False))
    else:
        report_human(records, arch, {"bolt": bolt_root, "spark": spark_root})
    return 1 if problems else 0


if __name__ == "__main__":
    raise SystemExit(main())
