#!/usr/bin/env python3
"""Host-only preflight and integrity-checked downloads. Never installs host software."""
from __future__ import annotations
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys

APACHE = "https://archive.apache.org/dist/"
GITCODE = "https://gitcode.com/helloxteen_/OmniOperatorDebugAgent/releases/download/tpcds/"
JDK = "https://github.com/AdoptOpenJDK/openjdk8-binaries/releases/download/jdk8u252-b09/"
SOURCES = {
    "iceberg": ("https://mirrors.huaweicloud.com/repository/maven/org/apache/iceberg/"
                "iceberg-spark-runtime-3.5_2.12/1.5.0/iceberg-spark-runtime-3.5_2.12-1.5.0.jar", "sha256",
                "3d6c0bd4ab8c82fcee4fae890edee39ab2012e3513feb65730985f6649b7d539"),
    "spark": (APACHE + "spark/spark-3.5.2/spark-3.5.2-bin-hadoop3.tgz", "sha512",
              "ae243483c2d07dc0feade02ac681956e9577e22935e32bb4ffca4fce02243682ca71dadeff9e6566153e132b0a71c518ded2dc58d08a124679843bffd3237539"),
    "hadoop": (APACHE + "hadoop/common/hadoop-3.2.0/hadoop-3.2.0.tar.gz", "sha256",
               "226b6cbdf769467250054b3abdf26df9f05fde44bbb82fe5d12d6993ea848f64"),
    "hive": (APACHE + "hive/hive-3.1.0/apache-hive-3.1.0-bin.tar.gz", "sha256",
             "f90b5988d4d81dafa97fa3059cfbb89ac6c8c1015b34b20f1e72902ddbb9927e"),
    "tez": (APACHE + "tez/0.10.0/apache-tez-0.10.0-bin.tar.gz", "sha512",
            "bfdd65d031bf92b078237e6653c3a918eec18641981b17461c7d1faeefcfae9c84ab3bee64622bc15f1e5c647e292e3aa0df004fd6da2cf1f85caad91b94755e"),
    "zookeeper": (APACHE + "zookeeper/zookeeper-3.4.6/zookeeper-3.4.6.tar.gz", "sha1",
                  "2a9e53f5990dfe0965834a525fbcad226bf93474"),
    "jdbc": ("https://repo.maven.apache.org/maven2/mysql/mysql-connector-java/5.1.49/mysql-connector-java-5.1.49.jar",
             "sha1", "cf76d2e4c9c3782a85c15c87bec5772b34ffd0e5"),
}
# The document matrix (200 executors x 8 cores x 23 GiB) has to fit on one host.
# Thresholds are per architecture so an x86_64 runner can be tuned without touching
# the aarch64 contract; every value can also be overridden from the environment for a
# smaller development box (PERF_REQUIRED_CPUS, PERF_REQUIRED_MEMORY_GIB, PERF_REQUIRED_DISK_GB).
ARCH_REQUIREMENTS = {
    "aarch64": {"cpus": 64, "memory_bytes": 416 * 1024**3, "disk_bytes": 500_000_000_000},
    "x86_64": {"cpus": 64, "memory_bytes": 416 * 1024**3, "disk_bytes": 500_000_000_000},
}

ARCH_SOURCES = {
    "aarch64": {
        "java": (JDK + "OpenJDK8U-jdk_aarch64_linux_hotspot_8u252b09.tar.gz", "sha256",
                 "536bf397d98174b376da9ed49d2f659d65c7310318d8211444f4b7ba7c15e453"),
        "tpcds": (GITCODE + "hive-testbench-hdp3-arm.zip", "sha256",
                  "11f5ea3a6a7d68fba7bca1543e1454109ced69bc134192da1d8d659e456c60de"),
    },
    "x86_64": {
        "java": (JDK + "OpenJDK8U-jdk_x64_linux_hotspot_8u252b09.tar.gz", "sha256",
                 "2b59b5282ff32bce7abba8ad6b9fde34c15a98f949ad8ae43e789bbd78fc8862"),
        "tpcds": (GITCODE + "hive-testbench-hdp3-x86.zip", "sha256",
                  "7248c0f9d3d4dfe8435cd6e8137c2023ed8008dcf9bc2d55ff7f2427699b81ee"),
    },
}

def digest(path: Path, algorithm: str = "sha256") -> str:
    h = hashlib.new(algorithm)
    with path.open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            h.update(block)
    return h.hexdigest()

def write_json(path: Path, value: dict) -> None:
    path.write_text(json.dumps(value, indent=2, ensure_ascii=False, allow_nan=False) + "\n")

def required(arch: str, key: str, override: str, multiplier: int = 1) -> int:
    raw = os.environ.get(override, "").strip()
    if raw:
        return int(raw) * multiplier
    return ARCH_REQUIREMENTS[arch][key]


def preflight(work: Path, results: Path) -> None:
    arch = os.environ.get("EXPECTED_ARCH", "aarch64")
    mem = {line.split(":")[0]: int(line.split()[1]) * 1024
           for line in Path("/proc/meminfo").read_text().splitlines() if line.split()[1].isdigit()}
    cpus = len(os.sched_getaffinity(0))
    available = mem["MemAvailable"]
    limit = Path("/sys/fs/cgroup/memory.max")
    if limit.exists() and limit.read_text().strip().isdigit():
        available = min(available, int(limit.read_text()))
    usage = shutil.disk_usage(work)
    required_cpus = required(arch, "cpus", "PERF_REQUIRED_CPUS")
    required_memory = required(arch, "memory_bytes", "PERF_REQUIRED_MEMORY_GIB", 1024**3)
    required_disk = required(arch, "disk_bytes", "PERF_REQUIRED_DISK_GB", 1_000_000_000)
    info = {"architecture": arch,
            "available_cpus": cpus, "available_memory_bytes": available,
            "free_disk_bytes": usage.free, "disk_partition": str(work),
            "yarn_vcores": 64, "yarn_memory_mb": 371200,
            "driver_cores": 8, "driver_memory": "20G", "requested_executors": 200,
            "executor_cores": 8, "executor_memory": "23g",
            "required_cpus": required_cpus, "required_memory_bytes": required_memory,
            "required_disk_bytes": required_disk}
    write_json(results / "preflight.json", info)
    shortfall = []
    if cpus < required_cpus:
        shortfall.append(f"cpus {cpus} < {required_cpus}")
    if available < required_memory:
        shortfall.append(f"memory {available} < {required_memory}")
    if usage.free < required_disk:
        shortfall.append(f"free disk on {work} {usage.free} < {required_disk}")
    if shortfall:
        raise RuntimeError(
            "Insufficient resources for the unchanged document configuration ("
            + "; ".join(shortfall) + "); see preflight.json")


def curl_environment() -> dict:
    """Mirror common.sh's iceberg_with_proxy so host downloads honour PERF_PROXY."""
    proxy = os.environ.get("PERF_PROXY", "").strip()
    if not proxy:
        return {}
    return {"http_proxy": proxy, "https_proxy": proxy,
            "HTTP_PROXY": proxy, "HTTPS_PROXY": proxy,
            "no_proxy": os.environ.get("no_proxy", "localhost,127.0.0.1,::1")}


def download(work: Path, results: Path, arch: str) -> None:
    archives = work / "downloads"
    archives.mkdir(exist_ok=True)
    records = {}
    for key, (url, algorithm, expected) in (SOURCES | ARCH_SOURCES[arch]).items():
        target = archives / url.rsplit("/", 1)[-1]
        # Offline layout agreed for this case: the component root
        # /home/runner/software/iceberg may hold the archives itself, its packages/
        # subdirectory is the historical location, and the sibling spark/ cache is
        # shared. A file name alone is never trusted; the release digest must match.
        caches = [Path("/home/runner/software/iceberg") / target.name,
                  Path("/home/runner/software/iceberg/packages") / target.name,
                  Path("/home/runner/software/spark/packages") / target.name]
        if not target.exists():
            cached = next((c for c in caches if c.is_file() and digest(c, algorithm) == expected), None)
            if cached is not None:
                print(f"[deps] reuse local {key}: {cached}", flush=True)
                shutil.copyfile(cached, target)
            else:
                print(f"[deps] {key} is not in the local dependency directory with "
                      f"{algorithm} {expected}; prefetch {caches[0]} to stay offline", flush=True)
                stale = [str(c) for c in caches if c.is_file()]
                if stale:
                    print(f"[deps] ignored local copies with another digest: {', '.join(stale)}", flush=True)
                part = target.with_name(target.name + ".part")
                print(f"[deps] downloading {key}: {url}", flush=True)
                subprocess.run(["curl", "-fSL", "--retry", "3", "--connect-timeout", "20",
                                "--max-time", "1800", "-o", str(part), url],
                               check=True, env=os.environ | curl_environment())
                if digest(part, algorithm) != expected:
                    raise RuntimeError(f"[deps] {key}: downloaded checksum mismatch; "
                                       f"prefetch {caches[0]} with {algorithm} {expected}")
                part.rename(target)
        if digest(target, algorithm) != expected:
            raise RuntimeError(f"[deps] {key}: checksum mismatch for {target}; "
                               f"prefetch {caches[0]} with {algorithm} {expected}")
        records[key] = {"url": url, "path": str(target), "algorithm": algorithm,
                        "expected": expected, "sha256": digest(target)}
    write_json(results / "sources.json", records)
    write_json(work / "sources.json", records)

if __name__ == "__main__":
    work, results = Path(os.environ["PERF_WORK_DIR"]), Path(os.environ["RESULTS_DIR"])
    if sys.argv[1] == "preflight":
        preflight(work, results)
    elif sys.argv[1] == "download":
        download(work, results, os.environ["EXPECTED_ARCH"])
    else:
        raise SystemExit("Unknown assets command")
