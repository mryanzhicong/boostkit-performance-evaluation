"""Keep the optimized jemalloc build on the BoostKit source and its switches."""

from __future__ import annotations

import json
import os
import subprocess
from pathlib import Path


SCRIPTS = Path(__file__).resolve().parents[1] / "scripts"
OPTIMIZED = SCRIPTS / "builders/optimized.sh"


def _source_selection(
    tmp_path: Path, offline_dir: Path, archive: str | None = ""
) -> tuple[str, str]:
    """Run the real selector and return (kind, path) without Docker."""
    work = tmp_path / "work"
    work.mkdir()
    archive_line = "" if archive is None else f"export JEMALLOC_SOURCE_ARCHIVE={archive}"
    script = f"""
set -euo pipefail
export PERF_WORK_DIR={work}
export JEMALLOC_OFFLINE_DIR={offline_dir}
export JEMALLOC_OFFLINE_SOURCE_DIR={offline_dir}/jemalloc-src
{archive_line}
source {OPTIMIZED}
jemalloc_select_source
printf '%s\\n' "$JEMALLOC_SOURCE_KIND"
printf '%s\\n' "$JEMALLOC_SOURCE_PATH"
"""
    completed = subprocess.run(
        ["bash", "-c", script],
        check=True,
        capture_output=True,
        text=True,
        env={**os.environ, "PERF_WORK_DIR": str(work)},
    )
    kind, path = completed.stdout.splitlines()
    return kind, path


def test_bundled_dev_archive_is_the_default(tmp_path: Path) -> None:
    offline = tmp_path / "offline"
    offline.mkdir()
    bundled = SCRIPTS.parent / "sources/jemalloc-dev.zip"

    kind, path = _source_selection(tmp_path, offline, archive=None)

    assert bundled.is_file()
    assert kind == "archive"
    assert path == str(bundled)


def test_dev_archive_commit_and_version_are_derived(tmp_path: Path) -> None:
    bundled = SCRIPTS.parent / "sources/jemalloc-dev.zip"
    source = tmp_path / "source"
    source.mkdir()
    script = f"""
set -euo pipefail
export SOFTWARE_VERSION=5.4.0
source {OPTIMIZED}
JEMALLOC_SOURCE_COMMIT="$(jemalloc_archive_commit {bundled})"
jemalloc_seed_source_version {source}
printf '%s\\n' "$JEMALLOC_SOURCE_COMMIT"
cat {source}/VERSION
"""

    output = subprocess.run(
        ["bash", "-c", script], check=True, capture_output=True, text=True
    ).stdout.splitlines()

    assert output[-2] == "6e99e7e65920f0e3bf6ed43b01f3a7e510f1fe1b"
    assert output[-1] == "5.4.0-0-g6e99e7e65920f0e3bf6ed43b01f3a7e510f1fe1b"


def test_stock_upstream_archive_is_not_selected(tmp_path: Path) -> None:
    offline = tmp_path / "offline"
    offline.mkdir()
    (offline / "jemalloc-5.4.0.tar.bz2").write_bytes(b"stock")

    kind, path = _source_selection(tmp_path, offline)

    assert kind == "git"
    assert path.endswith("/work/jemalloc-src")


def test_explicit_boostkit_archive_is_selected(tmp_path: Path) -> None:
    offline = tmp_path / "offline"
    offline.mkdir()
    archive = offline / "jemalloc-5.4.0-boostkit.tar.bz2"
    archive.write_bytes(b"boostkit")

    kind, path = _source_selection(tmp_path, offline)

    assert kind == "archive"
    assert path == str(archive)


def test_offline_source_tree_is_selected(tmp_path: Path) -> None:
    offline = tmp_path / "offline"
    source = offline / "jemalloc-src"
    source.mkdir(parents=True)
    (source / "configure").write_text("#!/bin/sh\n", encoding="utf-8")

    kind, path = _source_selection(tmp_path, offline)

    assert kind == "directory"
    assert path == str(source)


def test_build_variant_keeps_only_stable_parameters(tmp_path: Path) -> None:
    lib = tmp_path / "libjemalloc.so.2"
    lib.write_bytes(b"\x7fELF")
    output = tmp_path / "build_variant.json"
    script = f"""
set -euo pipefail
export PERF_WORK_DIR={tmp_path}
export JEMALLOC_IMAGE=test-image
export JEMALLOC_COMPILER_VERSION='gcc (test) 15.1'
export JEMALLOC_CONFIGURE_SUMMARY='--with-lg-ngroup=1 --disable-stats'
export JEMALLOC_NGROUP=1
export JEMALLOC_SOURCE_COMMIT=0123456789abcdef
export JEMALLOC_SOURCE_TREE=abcdef0123456789
export JEMALLOC_SOURCE_BRANCH=master
source {OPTIMIZED}
jemalloc_write_build_variant {output} 5.4.0 aarch64 run-1 {tmp_path}/install {lib} git \
  https://example.invalid/jemalloc.git master '' 'manifest-sha' 3 '' \
  '--with-lg-ngroup=1
--disable-stats'
"""
    subprocess.run(["bash", "-c", script], check=True, capture_output=True, text=True)

    payload = json.loads(output.read_text(encoding="utf-8"))
    assert payload["variant"] == "optimized"
    assert payload["parameters"] == {"variant": "optimized"}
    assert payload["software_version"] == "5.4.0"
    assert payload["optimization"]["configure_options"] == [
        "--with-lg-ngroup=1",
        "--disable-stats",
    ]
    assert payload["optimization"]["library_sha256"]
    assert payload["verification"] == {
        "preload": "passed",
        "stats_disabled": True,
        "lg_ngroup": 1,
        "runtime_check": "passed",
        "preload_log": "jemalloc-preload-check.txt",
        "runtime_check_log": "jemalloc-runtime-check.txt",
        "ngroup_macros": "jemalloc-ngroup-macros.txt",
    }


def test_builder_checks_tuning_instead_of_accepting_stock_build() -> None:
    text = OPTIMIZED.read_text(encoding="utf-8")
    common = (SCRIPTS / "common.sh").read_text(encoding="utf-8")

    assert "--with-lg-ngroup=1" in text
    assert "--disable-stats" in text
    assert "unrecognized option" in text
    assert "SC_LG_NGROUP" in text
    # `/dev/null` has no C suffix; without -x c GCC emits no -dM macros.
    assert "-dM -x c" in text
    assert "opt.oversize_threshold" in text
    assert "opt.abort_conf" in text
    assert "abort_conf:true,oversize_threshold:0" in common
    assert "sources/jemalloc-dev.zip" in common
    assert "jemalloc_seed_source_version" in text
    assert "unzip" in text
    assert "base.sh" not in text


def test_test_stage_reads_optimized_runtime_marker() -> None:
    test = (SCRIPTS / "stages/test.sh").read_text(encoding="utf-8")

    assert "jemalloc-runtime.env" in test
    assert "JEMALLOC_MALLOC_CONF" in test
    assert "JEMALLOC_RUNTIME_CHECK" in test
    assert 'runtime_vars=("MALLOC_CONF=${malloc_conf}")' in test
