#!/usr/bin/env python3
"""Prepare topology, Cypher import arguments and the pinned Driver's properties."""
import argparse
import json
import os
from pathlib import Path
import re
import secrets
import shlex
import sys
from urllib.parse import unquote, urlparse
from xml.etree.ElementTree import Element, SubElement, tostring


def cpu_list(text):
    cpus = set()
    for part in text.strip().split(","):
        first, _, last = part.partition("-")
        cpus.update(range(int(first), int(last or first) + 1))
    return cpus


def topology():
    """Select full SMT2 cores on one DB node and a separate Driver node."""
    available = os.sched_getaffinity(0)
    nodes = []
    for node in sorted(Path("/sys/devices/system/node").glob("node[0-9]*"),
                       key=lambda path: int(path.name[4:])):
        logical = cpu_list((node / "cpulist").read_text()) & available
        cores = set()
        for cpu in logical:
            siblings = cpu_list(Path(f"/sys/devices/system/cpu/cpu{cpu}/topology/thread_siblings_list").read_text())
            if len(siblings) == 2 and siblings <= logical:
                cores.add(tuple(sorted(siblings)))
        nodes.append((int(node.name[4:]), sorted(cores)))
    for db_node, db_cores in nodes:
        if len(db_cores) < 8:
            continue
        for driver_node, driver_cores in nodes:
            if driver_node != db_node and len(driver_cores) >= 16:
                fmt = lambda cores: ",".join(str(cpu) for pair in cores for cpu in pair)
                return {
                    "database_numa": db_node, "driver_numa": driver_node,
                    "database_4c": fmt(db_cores[:2]), "database_16c": fmt(db_cores[:8]),
                    "driver": fmt(driver_cores[:16]),
                }
    raise ValueError("the SF10 matrix requires 8 full SMT2 cores on one NUMA node and 16 on a separate node")


def import_args(path):
    # Reuse the pinned upstream import mapping without invoking its Docker wrapper.
    text = path.read_text(encoding="utf-8")
    marker = "neo4j-admin import "
    _, found, tail = text.partition(marker)
    if not found:
        raise ValueError("upstream neo4j-admin import command missing")
    fields = shlex.split(tail.replace("\\\n", "").replace("${NEO4J_CSV_POSTFIX}", "_0_0.csv"))
    maps = [item for item in fields if item.startswith(("--nodes=", "--relationships="))]
    if (len(maps) != 31 or fields[0] != "--id-type=INTEGER" or fields[-2:] != ["--delimiter", "|"]
            or len(fields) != len(maps) + 3
            or any(not re.fullmatch(r"--(?:nodes|relationships)=[A-Za-z_:]+=/import/(?:static|dynamic)/[A-Za-z_0-9]+\.csv", x)
                   for x in maps)):
        raise ValueError("unexpected upstream SF10 import arguments")
    return fields


def properties(template, frequencies, work, destination, name, tcr):
    enabled = [line for line in template.read_text().splitlines() if re.search(r"_enable\s*=", line)]
    if len(enabled) != 29 or any(not line.endswith("=true") for line in enabled):
        raise ValueError("expected all 29 official operation types enabled")
    overrides = {
        "endpoint": "bolt://neo4j-db:39687", "user": "neo4j",
        "password": (work / "private/password").read_text().strip(),
        "queryDir": str(work / "impls/cypher/queries"), "name": name,
        "results_dir": str(destination.parent / "results"), "mode": "execute_benchmark",
        "warmup": "6000", "operation_count": "30994", "thread_count": "16", "sk": "0",
        "time_unit": "MICROSECONDS", "results_log": "true",
        "ignore_scheduled_start_times": "false", "time_compression_ratio": tcr,
        "ldbc.snb.interactive.scale_factor": "10", "ldbc.snb.interactive.short_read_dissipation": "0.2",
        "ldbc.snb.interactive.update_parser": "CHAR_SEEKER",
        "ldbc.snb.interactive.parameters_dir": str(work / "parameters/substitution_parameters-sf10"),
        "ldbc.snb.interactive.updates_dir": str(work / "updates/social_network-sf10-numpart-1"),
    }
    lines = []
    for line in template.read_text().splitlines():
        key = line.split("=", 1)[0]
        lines.append(f"{key}={overrides.pop(key)}" if key in overrides else line)
    lines.extend(f"{key}={value}" for key, value in overrides.items())
    lines.append(frequencies.read_text().strip())
    with open(destination, "x", opener=lambda name, flags: os.open(name, flags, 0o600)) as output:
        output.write("\n".join(lines) + "\n")


def maven_settings(path):
    url = urlparse(os.environ["PERF_PROXY"])
    if url.scheme not in {"http", "https"} or not url.hostname:
        raise ValueError("PERF_PROXY must be an HTTP(S) proxy URL")
    root = Element("settings")
    proxy = SubElement(SubElement(root, "proxies"), "proxy")
    for key, value in {"id": "perf", "active": "true", "protocol": url.scheme,
                       "host": url.hostname, "port": str(url.port or (443 if url.scheme == "https" else 80)),
                       "username": unquote(url.username or ""), "password": unquote(url.password or "")}.items():
        if value:
            SubElement(proxy, key).text = value
    with open(path, "xb", opener=lambda name, flags: os.open(name, flags, 0o600)) as output:
        output.write(tostring(root))


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    commands = cli.add_subparsers(dest="command", required=True)
    commands.add_parser("topology")
    arguments = commands.add_parser("import-args")
    arguments.add_argument("path", type=Path)
    config = commands.add_parser("properties")
    for name in ("template", "frequencies", "work", "destination"):
        config.add_argument(name, type=Path)
    config.add_argument("name")
    config.add_argument("tcr", choices=("0.56", "0.28", "0.14", "0.07"))
    secret = commands.add_parser("password")
    secret.add_argument("path", type=Path)
    settings = commands.add_parser("maven-settings")
    settings.add_argument("path", type=Path)
    args = cli.parse_args()
    try:
        if args.command == "topology":
            print(json.dumps(topology()))
        elif args.command == "import-args":
            print("\n".join(import_args(args.path)))
        elif args.command == "properties":
            properties(args.template, args.frequencies, args.work, args.destination, args.name, args.tcr)
        elif args.command == "password":
            with open(args.path, "x", opener=lambda name, flags: os.open(name, flags, 0o600)) as output:
                output.write(secrets.token_hex(24) + "\n")
        else:
            maven_settings(args.path)
    except (OSError, ValueError, KeyError) as exc:
        print(f"Neo4j preparation failed: {exc}", file=sys.stderr)
        sys.exit(30)
