"""Hnswlib build variants must preserve the base benchmark path."""

import hashlib
import os
import platform
import re
import subprocess

import pytest

from catalog import ROOT, validate_case


CASE_DIR = ROOT / "software" / "SearchRec" / "hnswlib"


def test_case_uses_split_stages():
    case, errors = validate_case(CASE_DIR / "case.yaml", ROOT)
    assert errors == []
    assert case is not None
    assert case["execution"]["stages"]["build"]["script"] == "scripts/builders/dispatch.sh"
    assert case["outputs"]["build_variant"]["required"] is True


def _bash_handles_lowercase_expansion():
    """common.sh uses ${VAR,,}, which needs bash >= 4 (macOS ships 3.2)."""
    completed = subprocess.run(
        ["bash", "-c", 'x=AB; printf "%s" "${x,,}"'],
        capture_output=True,
        text=True,
        check=False,
    )
    return completed.returncode == 0 and completed.stdout == "ab"


def test_optimized_build_never_falls_back(tmp_path):
    """An unsupported target fails before building, and never runs the base build."""
    if not _bash_handles_lowercase_expansion():
        pytest.skip("host bash does not support ${VAR,,} (needs bash >= 4)")
    work_dir = tmp_path / "work"
    result_dir = tmp_path / "results"
    native = platform.machine().lower()
    other_arch = "x86_64" if native in ("aarch64", "arm64") else "aarch64"
    completed = subprocess.run(
        ["bash", "-c", 'source "$1"; build_hnswlib', "bash",
         str(CASE_DIR / "scripts" / "builders" / "dispatch.sh")],
        env={
            **os.environ,
            "PERF_VARIANT": "optimized",
            "PERF_WORK_DIR": str(work_dir),
            "RESULTS_DIR": str(result_dir),
            "EXPECTED_ARCH": other_arch,
        },
        capture_output=True,
        text=True,
        check=False,
    )
    assert completed.returncode != 0
    assert "runner is" in completed.stdout
    assert "not implemented" not in completed.stdout
    assert not work_dir.exists()
    assert not (result_dir / "build_variant.json").exists()


def test_optimized_builder_never_calls_the_base_build():
    """The optimized variant owns its whole build; it may not reuse base output."""
    text = (CASE_DIR / "scripts" / "builders" / "optimized.sh").read_text(encoding="utf-8")
    assert not re.search(r"^\s*build_hnswlib_base\b", text, re.MULTILINE)
    assert "aarch64-only" in text
    assert 'EXTRA_DEFINES' in text


def test_neon_patch_matches_declared_checksum():
    """The builder's pinned checksum must describe the patch shipped in the repo."""
    text = (CASE_DIR / "scripts" / "builders" / "optimized.sh").read_text(encoding="utf-8")
    declared = re.search(r'HNSWLIB_OPT_PATCH_SHA256="([0-9a-f]{64})"', text)
    assert declared is not None
    patch = CASE_DIR / "patches" / "hnswlib-0.8.0-neon.patch"
    assert patch.is_file()
    assert hashlib.sha256(patch.read_bytes()).hexdigest() == declared.group(1)
    assert "L2SqrSIMD16ExtNEON" in patch.read_text(encoding="utf-8")
    assert "InnerProductSIMD16ExtNEON" in patch.read_text(encoding="utf-8")


def test_standalone_rejects_unknown_variant():
    completed = subprocess.run(
        ["bash", str(CASE_DIR / "hnswlib_test.sh"), "--variant", "unknown"],
        capture_output=True,
        text=True,
        check=False,
    )
    assert completed.returncode == 10
    assert "invalid build variant" in completed.stdout


@pytest.mark.parametrize("variant", ["base", "optimized"])
def test_default_results_are_separate(variant, tmp_path):
    completed = subprocess.run(
        ["bash", "-c", 'source "$1"; configure_runtime_paths; printf "%s\\n" "$RESULTS_DIR"',
         "bash", str(CASE_DIR / "scripts" / "common.sh")],
        env={
            **os.environ,
            "PERF_VARIANT": variant,
            "PERF_RUN_ID": "unit-test",
            "PERF_WORK_DIR": str(tmp_path),
            "RESULTS_DIR": "",
        },
        capture_output=True,
        text=True,
        check=False,
    )
    assert completed.returncode == 0, completed.stderr
    suffix = "/0.8.0/optimized/unit-test" if variant == "optimized" else "/0.8.0/unit-test"
    assert completed.stdout.strip().endswith(suffix)
