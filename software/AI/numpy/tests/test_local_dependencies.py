"""Check the local (pre-staged) dependency contract of the numpy case.

Every download in this case is supposed to be tried from a local path first: a
hit that passes its checksum is used as-is, a miss falls back to the configured
mirrors, and a fallback that fails too returns 30.  These tests pin the parts of
that contract that need no network, no Docker daemon and no numpy build:

* a pre-staged container image archive is loaded from the shared cache;
* a missing archive is downloaded into the shared cache once, so the next run
  starts from it;
* a pre-staged archive without its ``.sha256sum`` gets the checksum fetched;
* the pre-staged dependency directories are mounted read-only into the
  container, and only when they exist on the host.
"""

from __future__ import annotations

import hashlib
from pathlib import Path

from test_container_lifecycle import (
    COMMON,
    host_arch,
    require_common,
    run_shell,
    write_fake_docker,
    write_image_archive,
)


def write_fake_curl(tmp_path: Path, source_dir: Path) -> None:
    """Serve ``source_dir`` entries to the last URL argument of curl."""
    (tmp_path / "curl").write_text(
        "#!/bin/sh\n"
        'target=""\n'
        'url=""\n'
        "while [ $# -gt 0 ]; do\n"
        '  case "$1" in\n'
        '    -o) target="$2"; shift 2 ;;\n'
        '    -*) shift ;;\n'
        '    *) url="$1"; shift ;;\n'
        "  esac\n"
        "done\n"
        'cp "${CURL_SOURCE_DIR}/$(basename "${url}")" "${target}"\n',
        encoding="utf-8",
    )
    (tmp_path / "curl").chmod(0o755)


def start_script(work: Path, results: Path) -> str:
    return (
        f'source "{COMMON}"; '
        f'PERF_WORK_DIR="{work}"; RESULTS_DIR="{results}"; '
        f'SCRIPT_DIR="{COMMON.parent}"; '
        "start_numpy_container"
    )


def test_pre_staged_image_archive_is_loaded_from_the_cache(tmp_path: Path) -> None:
    require_common("prepare_numpy_container_image")
    write_fake_docker(tmp_path)
    archive = write_image_archive(tmp_path, host_arch())
    work = tmp_path / "work"
    results = tmp_path / "results"
    work.mkdir()
    results.mkdir()
    completed = run_shell(
        start_script(work, results),
        tmp_path,
        NUMPY_IMAGE_ARCHIVE_DIR=str(tmp_path),
    )
    assert completed.returncode == 0, completed.stdout + completed.stderr
    output = completed.stdout + completed.stderr
    assert f"[deps] using the pre-staged container image archive {archive}" in output
    calls = (tmp_path / "docker-calls.log").read_text(encoding="utf-8")
    assert f"load --input {archive}" in calls


def test_missing_image_archive_is_downloaded_into_the_shared_cache(
    tmp_path: Path,
) -> None:
    require_common("prepare_numpy_container_image")
    write_fake_docker(tmp_path)
    fixture = tmp_path / "fixture"
    fixture.mkdir()
    source_archive = write_image_archive(fixture, host_arch())
    write_fake_curl(tmp_path, fixture)
    cache = tmp_path / "cache"
    work = tmp_path / "work"
    results = tmp_path / "results"
    work.mkdir()
    results.mkdir()
    completed = run_shell(
        start_script(work, results),
        tmp_path,
        NUMPY_IMAGE_ARCHIVE_DIR=str(cache),
        CURL_SOURCE_DIR=str(fixture),
    )
    assert completed.returncode == 0, completed.stdout + completed.stderr
    output = completed.stdout + completed.stderr
    archive = cache / source_archive.name
    assert archive.is_file(), output
    assert (cache / f"{archive.name}.sha256sum").is_file(), output
    assert f"[deps] no container image archive at {archive}" in output
    calls = (tmp_path / "docker-calls.log").read_text(encoding="utf-8")
    assert f"load --input {archive}" in calls


def test_pre_staged_archive_gets_a_missing_checksum(tmp_path: Path) -> None:
    require_common("prepare_numpy_container_image")
    write_fake_docker(tmp_path)
    fixture = tmp_path / "fixture"
    fixture.mkdir()
    source_archive = write_image_archive(fixture, host_arch())
    write_fake_curl(tmp_path, fixture)
    cache = tmp_path / "cache"
    cache.mkdir()
    archive = cache / source_archive.name
    archive.write_bytes(source_archive.read_bytes())
    work = tmp_path / "work"
    results = tmp_path / "results"
    work.mkdir()
    results.mkdir()
    completed = run_shell(
        start_script(work, results),
        tmp_path,
        NUMPY_IMAGE_ARCHIVE_DIR=str(cache),
        CURL_SOURCE_DIR=str(fixture),
    )
    assert completed.returncode == 0, completed.stdout + completed.stderr
    output = completed.stdout + completed.stderr
    checksum = cache / f"{archive.name}.sha256sum"
    assert checksum.is_file(), output
    assert f"[deps] fetching the missing checksum for the pre-staged archive" in output
    digest = hashlib.sha256(archive.read_bytes()).hexdigest()
    assert digest in checksum.read_text(encoding="utf-8")


def test_start_mounts_pre_staged_dependency_directories(tmp_path: Path) -> None:
    require_common("start_numpy_container")
    write_fake_docker(tmp_path)
    write_image_archive(tmp_path, host_arch())
    work = tmp_path / "work"
    results = tmp_path / "results"
    work.mkdir()
    results.mkdir()
    deps = tmp_path / "software" / "numpy"
    wheels = deps / "wheels" / host_arch()
    wheels.mkdir(parents=True)
    completed = run_shell(
        start_script(work, results),
        tmp_path,
        NUMPY_IMAGE_ARCHIVE_DIR=str(tmp_path),
        NUMPY_SOURCE_ARCHIVE_DIR=str(deps),
    )
    assert completed.returncode == 0, completed.stdout + completed.stderr
    calls = (tmp_path / "docker-calls.log").read_text(encoding="utf-8")
    run_line = next(line for line in calls.splitlines() if line.startswith("run --detach"))
    assert f"type=bind,source={deps},target={deps},readonly" in run_line
    assert f"type=bind,source={wheels},target={wheels},readonly" in run_line
    output = completed.stdout + completed.stderr
    assert f"[deps] mounting the read-only local dependency directory {deps}" in output
