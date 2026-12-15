from __future__ import annotations
import os
import platform
from pathlib import Path
import subprocess
import pytest

ROOT = Path(__file__).resolve().parents[1]
COMMON = ROOT / "scripts/common.sh"

def shell(code, **env):
    return subprocess.run(["bash", "-c", f'source "{COMMON}"; {code}'],
                          env=os.environ | env, capture_output=True, text=True)

def test_optimized_variant_is_supported(tmp_path):
    p = shell('configure_runtime_paths; printf "%s" "$PERF_VARIANT"',
              PERF_VARIANT="optimized", RESULTS_DIR=str(tmp_path), EXPECTED_ARCH=host_arch())
    assert p.returncode == 0, p.stderr
    assert p.stdout.endswith("optimized")

def test_unknown_variant_is_rejected(tmp_path):
    p = shell("configure_runtime_paths", PERF_VARIANT="tuned", RESULTS_DIR=str(tmp_path))
    assert p.returncode == 10

def test_dispatch_routes_both_variants():
    text = (ROOT / "scripts/builders/dispatch.sh").read_text()
    assert "build_velox_base" in text and "build_velox_optimized" in text

def test_optimized_builder_pins_both_sources():
    text = (ROOT / "scripts/builders/optimized.sh").read_text()
    assert "gluten_1.3.0_velox_1230" in text
    assert "gluten_1.3.0_velox_930" in text
    assert "7061cd347f47b6b735d08f025dfc6347699a832b" in text
    assert "dbf01f3c4d88f318dd29282df0ce2b8f08d68492" in text

def host_arch() -> str:
    machine = platform.machine().lower()
    return "x86_64" if machine in ("x86_64", "amd64") else "aarch64"


@pytest.mark.parametrize("arch,image", [("aarch64", "arm64"), ("x86_64", "amd64")])
def test_image_architecture_matches_each_architecture(arch, image):
    assert shell(f"validate_image_architecture {image}", EXPECTED_ARCH=arch).returncode == 0


@pytest.mark.parametrize("arch,image", [("aarch64", "amd64"), ("x86_64", "arm64")])
def test_wrong_image_architecture_is_rejected(arch, image):
    assert shell(f"validate_image_architecture {image}", EXPECTED_ARCH=arch).returncode == 30


def test_runner_architecture_mismatch_is_rejected():
    other = "x86_64" if host_arch() == "aarch64" else "aarch64"
    p = shell("configure_runtime_paths", EXPECTED_ARCH=other)
    assert p.returncode == 20
    assert "differs from EXPECTED_ARCH" in p.stdout + p.stderr


def test_runner_architecture_alias_is_accepted():
    alias = {"aarch64": "arm64", "x86_64": "amd64"}[host_arch()]
    p = shell("configure_runtime_paths; printf '%s' \"$EXPECTED_ARCH\"", EXPECTED_ARCH=alias)
    assert p.returncode == 0, p.stderr
    assert p.stdout.endswith(host_arch())


def test_unsupported_architecture_is_rejected():
    p = shell("configure_runtime_paths", EXPECTED_ARCH="ppc64le")
    assert p.returncode == 20

def test_refuses_results_inside_work_directory():
    p = shell("configure_runtime_paths", PERF_WORK_DIR="/home/runner/boostkit-perf/velox/unit",
              RESULTS_DIR="/home/runner/boostkit-perf/velox/unit/results")
    assert p.returncode == 10

def test_cleanup_is_idempotent_if_no_container():
    p = shell('docker() { return 1; }; remove_case_container')
    assert p.returncode == 0

def test_cleanup_refuses_unrelated_container():
    p = shell('docker() { if [[ "$1" == container ]]; then return 0; fi; echo other-run; }; remove_case_container')
    assert p.returncode == 70

def test_cleanup_removes_owned_container_even_when_collection_fails(tmp_path):
    p = shell('docker() { if [[ "$1" == inspect ]]; then echo unit; else echo "$*" >> "$CALLS"; fi; }; '
              'container_exec() { return 1; }; remove_case_container',
              PERF_RUN_ID="unit", CALLS=str(tmp_path / "calls"))
    assert p.returncode == 70
    calls = (tmp_path / "calls").read_text()
    assert "stop --time 30 boostkit-velox-" in calls and "rm boostkit-velox-" in calls

@pytest.mark.parametrize("work", ["/", "/home/runner/boostkit-perf/other/task",
                                  "/home/runner/boostkit-perf/velox/../other"])
def test_private_path_guard(work):
    p = shell("configure_runtime_paths", PERF_WORK_DIR=work)
    assert p.returncode == 10
