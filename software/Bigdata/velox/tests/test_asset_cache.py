"""The shared cache that keeps a tuned build from downloading its archives again."""
from __future__ import annotations
import hashlib
import importlib.util
import json
from pathlib import Path
import shutil

ROOT = Path(__file__).resolve().parents[1]


def load_assets():
    spec = importlib.util.spec_from_file_location("velox_assets_cache", ROOT / "scripts/assets.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def archive(path: Path, payload: bytes) -> tuple[str, str, str]:
    path.write_bytes(payload)
    return path.as_uri(), "sha256", hashlib.sha256(payload).hexdigest()


def isolate(assets, tmp_path, packages: bool = True):
    assets.STAGED_CACHES = [tmp_path / "packages"]
    assets.VELOX_CACHE_DIRS = [tmp_path / "cache"]
    if packages:
        assets.STAGED_CACHES[0].mkdir()
    assets.ARCH_SOURCES = {"aarch64": {}, "x86_64": {}}
    assets.ARCH_STAGED = {"aarch64": {}, "x86_64": {}}
    return assets.STAGED_CACHES[0], assets.VELOX_CACHE_DIRS[0]


def test_download_links_from_the_packages_directory(tmp_path):
    assets = load_assets()
    packages, _ = isolate(assets, tmp_path)
    assets.SOURCES = {"bundle": archive(tmp_path / "bundle-1.0.jar", b"jar")}
    (packages / "bundle-1.0.jar").write_bytes(b"jar")
    work, results = tmp_path / "work", tmp_path / "results"
    work.mkdir()
    results.mkdir()

    assets.download(work, results, "aarch64", "base")
    target = work / "downloads" / "bundle-1.0.jar"
    assert target.read_bytes() == b"jar"
    assert target.stat().st_ino == (packages / "bundle-1.0.jar").stat().st_ino
    assert set(json.loads((results / "sources.json").read_text())) == {"bundle"}


def test_download_publishes_a_fresh_fetch_into_the_cache(tmp_path):
    assets = load_assets()
    _, cache = isolate(assets, tmp_path, packages=False)
    assets.SOURCES = {"fresh": archive(tmp_path / "fresh-1.0.tar.gz", b"fresh")}
    work, results = tmp_path / "work", tmp_path / "results"
    work.mkdir()
    results.mkdir()

    assets.download(work, results, "aarch64", "base")
    assert (cache / "fresh-1.0.tar.gz").read_bytes() == b"fresh"
    # The next run has a fresh work directory and must reuse the cache by link.
    shutil.rmtree(work)
    work.mkdir()
    assets.download(work, results, "aarch64", "base")
    assert (work / "downloads" / "fresh-1.0.tar.gz").stat().st_ino == \
        (cache / "fresh-1.0.tar.gz").stat().st_ino


def test_download_refetches_a_corrupted_cache_entry(tmp_path):
    assets = load_assets()
    _, cache = isolate(assets, tmp_path, packages=False)
    assets.SOURCES = {"broken": archive(tmp_path / "broken-1.0.tar.gz", b"good")}
    work, results = tmp_path / "work", tmp_path / "results"
    work.mkdir()
    results.mkdir()
    assets.download(work, results, "aarch64", "base")
    cache_file = cache / "broken-1.0.tar.gz"
    cache_file.write_bytes(b"corrupt")
    shutil.rmtree(work)
    work.mkdir()

    assets.download(work, results, "aarch64", "base")
    assert (work / "downloads" / "broken-1.0.tar.gz").read_bytes() == b"good"


def test_publish_cache_falls_back_to_the_next_directory(tmp_path):
    assets = load_assets()
    blocker = tmp_path / "blocked"
    blocker.write_text("not a directory")
    cache = tmp_path / "cache"
    assets.VELOX_CACHE_DIRS = [blocker / "cache", cache]
    source = tmp_path / "source.tar.gz"
    source.write_bytes(b"payload")

    assets.publish_cache(source, "sha256", hashlib.sha256(b"payload").hexdigest())
    assert (cache / "source.tar.gz").read_bytes() == b"payload"
