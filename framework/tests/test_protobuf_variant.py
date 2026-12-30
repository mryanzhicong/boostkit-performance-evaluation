"""Protobuf base/optimized build selection must be explicit and safe."""

import json
import os
import pathlib
import subprocess

import pytest

from catalog import ROOT, validate_case


CASE_DIR = ROOT / "software" / "BaseLibsAndAcceleration" / "protobuf"
OPTIMIZED = CASE_DIR / "scripts" / "builders" / "optimized.sh"
CPUINFO = pathlib.Path("/proc/cpuinfo")


def _host_is_kunpeng950() -> bool:
    try:
        text = CPUINFO.read_text(encoding="utf-8", errors="replace")
    except OSError:
        return False
    return "CPU part" in text and "0xd06" in text


def _bash_major() -> int:
    completed = subprocess.run(
        ["bash", "-c", 'printf "%s" "${BASH_VERSINFO[0]:-0}"'],
        capture_output=True, text=True, check=False,
    )
    return int(completed.stdout or 0)


# The case scripts use bash 4 expansions (common.sh's ${value,,}); the CI and
# performance runners ship bash 5, but a developer macOS box may only have 3.2.
requires_bash4 = pytest.mark.skipif(
    _bash_major() < 4, reason="case scripts require bash 4+; local bash is older"
)


def test_protobuf_case_uses_split_stages():
    case, errors = validate_case(CASE_DIR / "case.yaml", ROOT)
    assert errors == []
    assert case is not None
    assert case["execution"]["stages"]["build"]["script"] == "scripts/builders/dispatch.sh"
    assert case["outputs"]["build_variant"]["required"] is True


def test_optimized_build_pins_the_kunpeng_tree_and_sve2_flags():
    source = OPTIMIZED.read_text(encoding="utf-8")
    assert "2b761929aca4026945905074658eac222e17307d" in source
    assert "f5dfc8a07086cbfd4ee8df96c9192d999bde8c02" in source
    assert "-march=armv8.5-a+crc+sve+sve2+sve2-bitperm" in source
    assert "-DCMAKE_CXX_STANDARD=23" in source


@requires_bash4
def test_optimized_tuning_is_isolated_to_aarch64():
    source = OPTIMIZED.read_text(encoding="utf-8")
    assert "protobuf_optimized_is_aarch64" in source
    assert "protobuf_optimized_stock_fallback" in source
    assert "build_protobuf_base" in source


@requires_bash4
@pytest.mark.parametrize(("architecture", "expected"), [("x86_64", "1"), ("aarch64", "0")])
def test_optimized_is_aarch64_follows_the_requested_architecture(architecture, expected):
    completed = subprocess.run(
        ["bash", "-c",
         'source "$1"; if protobuf_optimized_is_aarch64; then echo 0; else echo 1; fi',
         "bash", str(OPTIMIZED)],
        env={**os.environ, "EXPECTED_ARCH": architecture},
        capture_output=True,
        text=True,
        check=False,
    )
    assert completed.stdout.strip() == expected, completed.stdout + completed.stderr


@requires_bash4
def test_stock_fallback_records_an_untuned_variant(tmp_path):
    result_dir = tmp_path / "results"
    result_dir.mkdir()
    completed = subprocess.run(
        ["bash", "-c",
         'source "$1"; RESULTS_DIR="$2" EXPECTED_ARCH=x86_64 SOFTWARE_VERSION=33.0 '
         'PERF_RUN_ID=unit-test protobuf_optimized_write_stock_variant',
         "bash", str(OPTIMIZED), str(result_dir)],
        env={**os.environ, "EXPECTED_ARCH": "x86_64", "RESULTS_DIR": str(result_dir)},
        capture_output=True,
        text=True,
        check=False,
    )
    assert completed.returncode == 0, completed.stdout + completed.stderr
    payload = json.loads((result_dir / "build_variant.json").read_text(encoding="utf-8"))
    assert payload["variant"] == "optimized"
    assert payload["architecture"] == "x86_64"
    assert payload["source"]["mode"] == "upstream-stock"
    assert payload["source"]["patch_applied"] is False
    assert payload["optimization"]["tuned_paths_effective"] is False


@requires_bash4
def test_optimized_build_rejects_non_kunpeng_cpuinfo(tmp_path):
    cpuinfo = tmp_path / "cpuinfo"
    cpuinfo.write_text(
        "processor\t: 0\n"
        "Features\t: fp asimd sve sve2\n"
        "CPU implementer\t: 0x48\n"
        "CPU part\t: 0xd01\n",
        encoding="utf-8",
    )
    work_dir = tmp_path / "work"
    completed = subprocess.run(
        ["bash", "-c", 'source "$1"; protobuf_optimized_check_platform', "bash",
         str(OPTIMIZED)],
        env={
            **os.environ,
            "PROTOBUF_OPTIMIZED_CPUINFO": str(cpuinfo),
            "EXPECTED_ARCH": "aarch64",
        },
        capture_output=True,
        text=True,
        check=False,
    )
    if os.uname().machine not in ("arm64", "aarch64"):
        pytest.skip("the architecture gate fires before the CPU gate on this host")
    assert completed.returncode == 30
    assert "part=0xd01" in completed.stdout
    assert not work_dir.exists()


@requires_bash4
def test_optimized_build_rejects_missing_sve2(tmp_path):
    if os.uname().machine not in ("arm64", "aarch64"):
        pytest.skip("the CPU gate only runs on aarch64 hosts")
    cpuinfo = tmp_path / "cpuinfo"
    cpuinfo.write_text(
        "processor\t: 0\n"
        "Features\t: fp asimd sve\n"
        "CPU implementer\t: 0x48\n"
        "CPU part\t: 0xd06\n",
        encoding="utf-8",
    )
    completed = subprocess.run(
        ["bash", "-c", 'source "$1"; protobuf_optimized_check_platform', "bash",
         str(OPTIMIZED)],
        env={
            **os.environ,
            "PROTOBUF_OPTIMIZED_CPUINFO": str(cpuinfo),
            "EXPECTED_ARCH": "aarch64",
        },
        capture_output=True,
        text=True,
        check=False,
    )
    assert completed.returncode == 30
    assert "SVE2 feature is missing" in completed.stdout


def test_standalone_rejects_unknown_variant():
    completed = subprocess.run(
        ["bash", str(CASE_DIR / "protobuf_test.sh"), "--variant", "unknown"],
        capture_output=True,
        text=True,
        check=False,
    )
    assert completed.returncode == 10
    assert "invalid build variant" in completed.stdout


@pytest.mark.parametrize("variant", ["base", "optimized"])
def test_default_result_paths_are_separate(variant, tmp_path):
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
    suffix = "/33.0/optimized/unit-test" if variant == "optimized" else "/33.0/unit-test"
    assert completed.stdout.strip().endswith(suffix)
