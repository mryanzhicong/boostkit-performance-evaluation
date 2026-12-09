#!/usr/bin/env python3
"""Seed Conan's source cache with the fastest mirror for every dependency.

Bolt's Conan recipes list several mirrors per source (overseas hosts first). On
lab networks those hosts can be orders of magnitude slower than domestic mirrors,
so the build would spend hours downloading sources. This script reads the
dependency graph, probes every mirror listed in the matching conandata.yml, and
pre-populates $CONAN_HOME/source-backup/s/<sha256> with a verified copy. Conan
then skips its own download.
"""
from __future__ import annotations

import concurrent.futures
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

import yaml

PROBE_TIMEOUT = 12
PROBE_RANGE = 2 << 20
DOWNLOAD_TIMEOUT = 900


def log(message: str) -> None:
    print(f"[bolt-prewarm] {message}", flush=True)


def run(args: list[str], cwd: Path, capture: bool = True) -> subprocess.CompletedProcess:
    return subprocess.run(args, cwd=cwd, capture_output=capture, text=True, check=False)


def graph_sources(bolt_root: Path) -> set[tuple[str, str]]:
    """Return (name, version) pairs from the Conan dependency graph."""
    args = [
        "conan", "graph", "info", "../..",
        "--name=bolt", "--version=main",
        "-s", "&:build_type=Release", "-s", "build_type=Release",
        "-pr:h", "host-profile", "-pr:b", "build-profile",
        "-o", "bolt/*:spark_compatible=True", "-o", "bolt/*:enable_jit=False",
        "--format=json",
    ]
    build_dir = bolt_root / "_build" / "Release"
    build_dir.mkdir(parents=True, exist_ok=True)
    result = run(args, cwd=build_dir)
    if result.returncode != 0:
        raise RuntimeError(f"conan graph info failed: {result.stderr[-2000:]}")
    data = json.loads(result.stdout)
    pairs: set[tuple[str, str]] = set()
    for node in data.get("graph", {}).get("nodes", {}).values():
        ref = node.get("ref") or ""
        if "/" not in ref or "@" in ref:
            continue
        name, _, version = ref.partition("/")
        version = version.split("#", 1)[0]
        if name and version:
            pairs.add((name, version))
    return pairs


def recipe_sources(recipes_root: Path, name: str, version: str) -> list[tuple[str, str]]:
    """Collect (url, sha256) pairs for one package version."""
    package_dir = recipes_root / name
    if not package_dir.is_dir():
        return []
    candidates = list(package_dir.glob("*/conandata.yml"))
    found: list[tuple[str, str]] = []
    for path in candidates:
        try:
            data = yaml.safe_load(path.read_text()) or {}
        except yaml.YAMLError:
            continue
        sources = data.get("sources")
        if not isinstance(sources, dict):
            continue
        entry = None
        if version in sources:
            entry = sources[version]
        elif "url" in sources:
            entry = sources
        if entry is None:
            continue
        entries = entry if isinstance(entry, list) else [entry]
        for item in entries:
            if not isinstance(item, dict):
                continue
            urls = item.get("url")
            digest = item.get("sha256")
            if not digest:
                continue
            if isinstance(urls, str):
                urls = [urls]
            for url in urls or []:
                if not isinstance(url, str) or not url.startswith("http"):
                    continue
                found.append((url, digest))
                # The lab GitHub mirror is much faster than the release CDN.
                if url.startswith("https://github.com/"):
                    found.append((f"https://gh-proxy.test.osinfra.cn/{url}", digest))
                # SourceForge serves the file only through its download endpoint.
                if url.startswith("https://sourceforge.net/") and not url.endswith("/download"):
                    found.append((f"{url}/download", digest))
    return found


def probe(url: str) -> tuple[float, str]:
    args = [
        "curl", "-sS", "-L", "-m", str(PROBE_TIMEOUT), "--range", f"0-{PROBE_RANGE - 1}",
        "-o", "/dev/null", "-w", "%{speed_download}", url,
    ]
    result = subprocess.run(args, capture_output=True, text=True)
    try:
        return float(result.stdout.strip() or 0), url
    except ValueError:
        return 0.0, url


def fetch(url: str, digest: str, cache: Path) -> bool:
    target = cache / digest
    if target.is_file() and file_sha256(target) == digest:
        return True
    part = cache / f"{digest}.part"
    result = subprocess.run(
        ["curl", "-fSL", "--retry", "2", "-m", str(DOWNLOAD_TIMEOUT), "-o", str(part), url],
        capture_output=True, text=True,
    )
    if result.returncode != 0:
        part.unlink(missing_ok=True)
        return False
    if file_sha256(part) != digest:
        log(f"checksum mismatch: {url}")
        part.unlink(missing_ok=True)
        return False
    part.replace(target)
    # Conan marks in-flight downloads with a .dirty file; a stale marker makes it
    # ignore an otherwise complete backup and download the source again.
    (cache / f"{digest}.dirty").unlink(missing_ok=True)
    return True


def file_sha256(path: Path) -> str:
    hasher = hashlib.sha256()
    with path.open("rb") as stream:
        for block in iter(lambda: stream.read(1 << 20), b""):
            hasher.update(block)
    return hasher.hexdigest()


def seed_from_local(cache: Path, local: Path, wanted: dict[str, list[str]]) -> int:
    """Copy pre-downloaded archives into Conan's source cache.

    `local` holds files named after their sha256, the same layout Conan expects
    under `source-backup/s`. A verified copy makes Conan skip the network for
    that dependency, which is what a GitHub outage otherwise blocks.
    """
    if not local.is_dir():
        return 0
    seeded = 0
    for digest in sorted(wanted):
        target = cache / digest
        if target.is_file():
            continue
        candidate = local / digest
        if not candidate.is_file() or file_sha256(candidate) != digest:
            continue
        try:
            os.link(candidate, target)
        except OSError:
            shutil.copy2(candidate, target)
        (cache / f"{digest}.dirty").unlink(missing_ok=True)
        seeded += 1
    return seeded


def main() -> int:
    if len(sys.argv) not in (3, 4):
        log("usage: prewarm_sources.py <bolt-source> <conan-home> [local-cache]")
        return 2
    bolt_root = Path(sys.argv[1]).resolve()
    conan_home = Path(sys.argv[2]).resolve()
    local = Path(sys.argv[3]).resolve() if len(sys.argv) == 4 else None
    recipes_root = conan_home / "conan-center-index" / "recipes"
    cache = conan_home / "source-backup" / "s"
    cache.mkdir(parents=True, exist_ok=True)

    try:
        pairs = graph_sources(bolt_root)
    except Exception as error:  # noqa: BLE001 - the build continues without prewarming
        log(f"cannot read the dependency graph: {error}")
        return 0
    log(f"dependency graph: {len(pairs)} packages")

    wanted: dict[str, list[str]] = {}
    for name, version in sorted(pairs):
        for url, digest in recipe_sources(recipes_root, name, version):
            wanted.setdefault(digest, []).append(url)

    if local is not None:
        seeded = seed_from_local(cache, local, wanted)
        log(f"pre-downloaded archives: {len(list(local.glob('*'))) if local.is_dir() else 0}, "
            f"seeded from {local}: {seeded}")

    missing = {digest: urls for digest, urls in wanted.items() if not (cache / digest).is_file()}
    log(f"source archives: {len(wanted)}, missing: {len(missing)}")
    if not missing:
        return 0

    best_url: dict[str, str] = {}
    best_speed: dict[str, float] = {}
    with concurrent.futures.ThreadPoolExecutor(max_workers=32) as pool:
        probes = {
            pool.submit(probe, url): (digest, url)
            for digest, urls in missing.items() for url in urls
        }
        for future in concurrent.futures.as_completed(probes):
            digest, url = probes[future]
            try:
                speed, _ = future.result()
            except Exception:  # noqa: BLE001
                continue
            if speed > best_speed.get(digest, 0):
                best_speed[digest] = speed
                best_url[digest] = url

    failures = 0
    for digest, urls in sorted(missing.items()):
        url = best_url.get(digest) or urls[0]
        log(f"fetching {digest[:12]} from {url}")
        if not fetch(url, digest, cache):
            failures += 1
    log(f"prewarm finished, failures: {failures}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
