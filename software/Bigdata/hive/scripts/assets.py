#!/usr/bin/env python3
"""Host-side preflight, NUMA pinning resolver, and checksum-verified downloads."""

from __future__ import annotations

import hashlib
import json
import os
import shutil
import subprocess
import sys
from pathlib import Path
from typing import Any

APACHE = "https://archive.apache.org/dist/"
HUAWEI_APACHE = "https://repo.huaweicloud.com/apache/"
GITCODE = "https://gitcode.com/helloxteen_/OmniOperatorDebugAgent/releases/download/tpcds/"
JDK_BASE = "https://github.com/AdoptOpenJDK/openjdk8-binaries/releases/download/jdk8u252-b09/"
MAVEN = "https://repo1.maven.org/maven2/"

COMMON_SOURCES: dict[str, tuple[list[str], str, str]] = {
    "hadoop": (
        [APACHE + "hadoop/common/hadoop-3.2.0/hadoop-3.2.0.tar.gz"],
        "sha256",
        "226b6cbdf769467250054b3abdf26df9f05fde44bbb82fe5d12d6993ea848f64",
    ),
    "hive": (
        [APACHE + "hive/hive-3.1.0/apache-hive-3.1.0-bin.tar.gz"],
        "sha256",
        "f90b5988d4d81dafa97fa3059cfbb89ac6c8c1015b34b20f1e72902ddbb9927e",
    ),
    "tez": (
        [
            HUAWEI_APACHE + "tez/0.10.0/apache-tez-0.10.0-bin.tar.gz",
            APACHE + "tez/0.10.0/apache-tez-0.10.0-bin.tar.gz",
        ],
        "sha512",
        "bfdd65d031bf92b078237e6653c3a918eec18641981b17461c7d1faeefcfae9c84ab3bee64622bc15f1e5c647e292e3aa0df004fd6da2cf1f85caad91b94755e",
    ),
    "zookeeper": (
        [
            HUAWEI_APACHE + "zookeeper/zookeeper-3.6.2/apache-zookeeper-3.6.2-bin.tar.gz",
            APACHE + "zookeeper/zookeeper-3.6.2/apache-zookeeper-3.6.2-bin.tar.gz",
        ],
        "sha256",
        "476f6fce10f9528e3a4ad00e6cd1714563f602dd4924db78e506c0df28fea1e5",
    ),
    "jdbc": (
        [MAVEN + "mysql/mysql-connector-java/5.1.49/mysql-connector-java-5.1.49.jar"],
        "sha1",
        "cf76d2e4c9c3782a85c15c87bec5772b34ffd0e5",
    ),
    "snappy_java": (
        [MAVEN + "org/xerial/snappy/snappy-java/1.1.10.5/snappy-java-1.1.10.5.jar"],
        "sha1",
        "ac605269f3598506196e469f1fb0d7ed5c55059e",
    ),
}

ARCH_SOURCES: dict[str, dict[str, tuple[list[str], str, str]]] = {
    "aarch64": {
        "java": (
            [JDK_BASE + "OpenJDK8U-jdk_aarch64_linux_hotspot_8u252b09.tar.gz"],
            "sha256",
            "536bf397d98174b376da9ed49d2f659d65c7310318d8211444f4b7ba7c15e453",
        ),
        "tpcds": (
            [GITCODE + "hive-testbench-hdp3-arm.zip"],
            "sha256",
            "11f5ea3a6a7d68fba7bca1543e1454109ced69bc134192da1d8d659e456c60de",
        ),
    },
    "x86_64": {
        "java": (
            [JDK_BASE + "OpenJDK8U-jdk_x64_linux_hotspot_8u252b09.tar.gz"],
            "sha256",
            "2b59b5282ff32bce7abba8ad6b9fde34c15a98f949ad8ae43e789bbd78fc8862",
        ),
        "tpcds": (
            [GITCODE + "hive-testbench-hdp3-x86.zip"],
            "sha256",
            "7248c0f9d3d4dfe8435cd6e8137c2023ed8008dcf9bc2d55ff7f2427699b81ee",
        ),
    },
}


def digest(path: Path, algorithm: str = "sha256") -> str:
    h = hashlib.new(algorithm)
    with path.open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            h.update(block)
    return h.hexdigest()


def write_json(path: Path, value: dict[str, Any]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, indent=2, ensure_ascii=False, allow_nan=False) + "\n", encoding="utf-8")


def parse_cpulist(spec: str) -> list[int]:
    cpus: list[int] = []
    for part in spec.strip().split(","):
        part = part.strip()
        if not part:
            continue
        if "-" in part:
            start_s, end_s = part.split("-", 1)
            cpus.extend(range(int(start_s), int(end_s) + 1))
        else:
            cpus.append(int(part))
    return cpus


def format_cpulist(cpus: list[int]) -> str:
    if not cpus:
        return ""
    ordered = sorted(set(cpus))
    ranges: list[str] = []
    start = prev = ordered[0]
    for cpu in ordered[1:]:
        if cpu == prev + 1:
            prev = cpu
        else:
            ranges.append(f"{start}-{prev}" if start != prev else str(start))
            start = prev = cpu
    ranges.append(f"{start}-{prev}" if start != prev else str(start))
    return ",".join(ranges)


def read_numa_topology(node_root: Path = Path("/sys/devices/system/node")) -> list[tuple[int, list[int]]]:
    nodes: list[tuple[int, list[int]]] = []
    if not node_root.is_dir():
        return nodes
    for entry in node_root.iterdir():
        if not entry.name.startswith("node") or not entry.name[4:].isdigit():
            continue
        cpulist_path = entry / "cpulist"
        if not cpulist_path.is_file():
            continue
        cpus = parse_cpulist(cpulist_path.read_text(encoding="utf-8"))
        if cpus:
            nodes.append((int(entry.name[4:]), cpus))
    nodes.sort(key=lambda item: item[0])
    return nodes


def select_numa_pinning(
    nodes: list[tuple[int, list[int]]],
    requested_cpus: int,
    target_nodes: int,
    override_cpuset: str = "",
    override_memset: str = "",
) -> tuple[str, str]:
    """Select `requested_cpus` strictly inside the first `target_nodes` NUMA nodes.

    On aarch64 (e.g., Kunpeng 950: 4 nodes x 96 CPUs), target_nodes=1 picks 64 CPUs
    from node 0 (`0-63`, mems `0`).
    On x86_64 (e.g., EPYC 9654: 8 nodes x 48 CPUs), target_nodes=2 spreads 64 CPUs
    evenly across node 0 and node 1 (32 + 32 = 64, preferring lower physical-core IDs
    on each node, mems `0-1`).
    """
    if override_cpuset or override_memset:
        return override_cpuset or "none", override_memset or "none"
    if not nodes:
        return "none", "none"
    if len(nodes) < target_nodes:
        raise RuntimeError(
            f"host exposes {len(nodes)} NUMA node(s), fewer than requested target_nodes={target_nodes}"
        )
    chosen_nodes = nodes[:target_nodes]
    total_available = sum(len(cpus) for _, cpus in chosen_nodes)
    if total_available < requested_cpus:
        raise RuntimeError(
            f"first {target_nodes} NUMA node(s) provide only {total_available} CPUs, "
            f"cannot satisfy requested {requested_cpus} CPUs"
        )
    picked_cpus: list[int] = []
    remaining = requested_cpus
    # Allocate evenly across chosen nodes so each node contributes its physical cores first.
    quotas = [0] * len(chosen_nodes)
    for idx in range(len(chosen_nodes)):
        nodes_left = len(chosen_nodes) - idx
        share = (remaining + nodes_left - 1) // nodes_left
        take = min(share, len(chosen_nodes[idx][1]))
        quotas[idx] = take
        remaining -= take
    for idx in range(len(chosen_nodes)):
        if remaining <= 0:
            break
        spare = len(chosen_nodes[idx][1]) - quotas[idx]
        add = min(spare, remaining)
        quotas[idx] += add
        remaining -= add
    for (node_id, cpus), count in zip(chosen_nodes, quotas):
        picked_cpus.extend(cpus[:count])
    node_ids = [node_id for node_id, _ in chosen_nodes]
    return format_cpulist(picked_cpus), format_cpulist(node_ids)


def parse_memory_bytes(spec: str) -> int:
    text = spec.strip().lower()
    multipliers = {"k": 1024, "m": 1024**2, "g": 1024**3, "t": 1024**4}
    if text[-1] in multipliers:
        return int(float(text[:-1]) * multipliers[text[-1]])
    return int(text)


def preflight(work: Path, results: Path) -> None:
    meminfo = {
        line.split(":")[0]: int(line.split()[1]) * 1024
        for line in Path("/proc/meminfo").read_text(encoding="utf-8").splitlines()
        if len(line.split()) >= 2 and line.split()[1].isdigit()
    }
    available_cpus = len(os.sched_getaffinity(0))
    available_mem = meminfo.get("MemAvailable", 0)
    cgroup_limit = Path("/sys/fs/cgroup/memory.max")
    if cgroup_limit.is_file() and cgroup_limit.read_text(encoding="utf-8").strip().isdigit():
        available_mem = min(available_mem, int(cgroup_limit.read_text(encoding="utf-8").strip()))
    free_disk = shutil.disk_usage(work).free

    requested_cpus = int(os.environ.get("HIVE_CONTAINER_CPUS", "64"))
    requested_mem = parse_memory_bytes(os.environ.get("HIVE_CONTAINER_MEMORY", "256g"))
    # Dataset scale adapts to the runner: aarch64 (2.5TB) keeps SF100;
    # x86_64 (622GB shared /home) uses SF30 so generation + ORC copies fit.
    if os.environ.get("EXPECTED_ARCH") == "x86_64":
        # x86_64 runner: fixed SF30 — the shared 622GB disk cannot fit SF100,
        # and any stale HIVE_SCALE env override is deliberately ignored here.
        scale = 30
    else:
        scale = int(os.environ.get("HIVE_SCALE", "100"))
    replication = int(os.environ.get("HIVE_REPLICATION", "1"))
    # Raw text + ORC + temp overhead: ~2.0 GB per SF unit for 1x replication (+0.5 GB per extra replica).
    required_disk = max(20 * 1024**3, int(scale * (1.5 + 0.5 * replication) * 1024**3))

    nodes = read_numa_topology()
    target_nodes = int(os.environ.get("HIVE_NUMA_NODES", "1" if os.environ.get("EXPECTED_ARCH") == "aarch64" else "2"))
    cpuset, memset = select_numa_pinning(
        nodes,
        requested_cpus=requested_cpus,
        target_nodes=target_nodes,
        override_cpuset=os.environ.get("HIVE_CPUSET", ""),
        override_memset=os.environ.get("HIVE_MEMSET", ""),
    )

    info = {
        "architecture": os.environ.get("EXPECTED_ARCH", ""),
        "available_cpus": available_cpus,
        "available_memory_bytes": available_mem,
        "free_disk_bytes": free_disk,
        "debug_expected_arch_raw": repr(os.environ.get("EXPECTED_ARCH")),
        "debug_hive_scale_raw": repr(os.environ.get("HIVE_SCALE")),
        "debug_scale_default": _scale_default,
        "requested_cpus": requested_cpus,
        "requested_memory_bytes": requested_mem,
        "required_disk_bytes": required_disk,
        "target_numa_nodes": target_nodes,
        "resolved_cpuset": cpuset,
        "resolved_memset": memset,
        "scale_factor": scale,
        "replication": replication,
    }
    write_json(results / "preflight.json", info)
    if available_cpus < requested_cpus:
        raise RuntimeError(f"insufficient CPUs: available={available_cpus}, required={requested_cpus}")
    if available_mem < requested_mem:
        raise RuntimeError(
            f"insufficient available memory: available={available_mem // (1024**3)} GiB, "
            f"required={requested_mem // (1024**3)} GiB"
        )
    if free_disk < required_disk:
        raise RuntimeError(
            f"insufficient free disk under {work}: free={free_disk // (1024**3)} GiB, "
            f"required={required_disk // (1024**3)} GiB"
        )


def search_cached_file(filename: str, offline_dir: Path) -> list[Path]:
    candidates = [
        offline_dir / filename,
        offline_dir / "packages" / filename,
        Path("/home/runner/software/zookeeper") / filename,
        Path("/home/runner/software/hadoop") / filename,
        Path("/home/runner/software/tez") / filename,
        Path("/home/runner/software/jdk") / filename,
        Path("/home/runner/software/tpcds") / filename,
        Path("/home/runner/software/spark/packages") / filename,
    ]
    return [p for p in candidates if p.is_file()]


def download_all(work: Path, results: Path, arch: str) -> None:
    if arch not in ARCH_SOURCES:
        raise RuntimeError(f"unsupported architecture: {arch}")
    offline_dir = Path(os.environ.get("HIVE_OFFLINE_DIR", "/home/runner/software/hive"))
    proxy = os.environ.get("PERF_PROXY", "").strip()
    env = os.environ.copy()
    if proxy:
        env["http_proxy"] = proxy
        env["https_proxy"] = proxy

    archives = work / "downloads"
    archives.mkdir(parents=True, exist_ok=True)
    records: dict[str, Any] = {}
    all_sources = {**COMMON_SOURCES, **ARCH_SOURCES[arch]}

    for key, (urls, algorithm, expected) in all_sources.items():
        filename = urls[0].rsplit("/", 1)[-1]
        target = archives / filename
        source_used = ""
        if target.is_file() and digest(target, algorithm) == expected:
            source_used = str(target)
        else:
            for cached in search_cached_file(filename, offline_dir):
                if digest(cached, algorithm) == expected:
                    print(f"[hive] using cached {key}: {cached}", flush=True)
                    print(f"[deps] reuse local {key}: {cached}", flush=True)
                    shutil.copyfile(cached, target)
                    source_used = str(cached)
                    break
            if not source_used:
                part = target.with_name(target.name + ".part")
                last_err: Exception | None = None
                for url in urls:
                    print(f"[hive] downloading {key}: {url}", flush=True)
                    try:
                        subprocess.run(
                            [
                                "curl", "-fSL", "--retry", "3", "--connect-timeout", "30",
                                "--max-time", "1800", "-o", str(part), url,
                            ],
                            env=env,
                            check=True,
                        )
                        actual = digest(part, algorithm)
                        if actual != expected:
                            part.unlink(missing_ok=True)
                            raise RuntimeError(
                                f"{key}: {algorithm} mismatch from {url}: got {actual}, expected {expected}"
                            )
                        part.replace(target)
                        source_used = url
                        break
                    except Exception as exc:
                        last_err = exc
                        part.unlink(missing_ok=True)
                if not source_used:
                    raise RuntimeError(f"failed to fetch {key}: {last_err}")
        if digest(target, algorithm) != expected:
            raise RuntimeError(f"{key}: final {algorithm} verification failed")
        records[key] = {
            "source": source_used,
            "urls": urls,
            "path": str(target),
            "algorithm": algorithm,
            "expected": expected,
            "sha256": digest(target, "sha256"),
        }

    write_json(results / "sources.json", records)
    write_json(work / "sources.json", records)


def main() -> int:
    if len(sys.argv) < 2:
        raise SystemExit("Usage: assets.py <resolve-numa|preflight|download>")
    action = sys.argv[1]
    if action == "resolve-numa":
        nodes = read_numa_topology()
        requested_cpus = int(os.environ.get("HIVE_CONTAINER_CPUS", "64"))
        target_nodes = int(
            os.environ.get("HIVE_NUMA_NODES", "1" if os.environ.get("EXPECTED_ARCH") == "aarch64" else "2")
        )
        cpuset, memset = select_numa_pinning(
            nodes,
            requested_cpus=requested_cpus,
            target_nodes=target_nodes,
            override_cpuset=os.environ.get("HIVE_CPUSET", ""),
            override_memset=os.environ.get("HIVE_MEMSET", ""),
        )
        print(f"{cpuset} {memset}")
        return 0

    work = Path(os.environ["PERF_WORK_DIR"])
    results = Path(os.environ["RESULTS_DIR"])
    if action == "preflight":
        preflight(work, results)
    elif action == "download":
        download_all(work, results, os.environ["EXPECTED_ARCH"])
    else:
        raise SystemExit(f"Unknown action: {action}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
