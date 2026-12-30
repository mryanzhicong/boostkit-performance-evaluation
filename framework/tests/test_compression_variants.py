"""Check compression cases keep a safe base/optimized build selection."""

import hashlib
import json
import os
import platform
import shutil
import subprocess

import pytest

from catalog import ROOT, validate_case


@pytest.mark.parametrize("software", ["snappy"])
def test_compression_variant_dispatch(software, tmp_path):
    case_dir = ROOT / "software" / "BaseLibsAndAcceleration" / software
    case, errors = validate_case(case_dir / "case.yaml", ROOT)
    assert errors == []
    assert case is not None
    assert case["execution"]["stages"]["build"]["script"] == "scripts/builders/dispatch.sh"
    assert case["outputs"]["build_variant"]["required"] is True

    work_dir = tmp_path / "work"
    result_dir = tmp_path / "results"
    completed = subprocess.run(
        [
            "bash", "-c", 'source "$1"; "build_$2"', "bash",
            str(case_dir / "scripts" / "builders" / "dispatch.sh"), software,
        ],
        env={
            **os.environ,
            "PERF_VARIANT": "optimized",
            "PERF_WORK_DIR": str(work_dir),
            "RESULTS_DIR": str(result_dir),
        },
        capture_output=True,
        text=True,
        check=False,
    )
    assert completed.returncode == 30
    assert f"optimized {software} build is not implemented" in completed.stdout
    assert not work_dir.exists()
    assert not (result_dir / "build_variant.json").exists()


def test_zstd_optimized_builds_stock_outside_aarch64(tmp_path):
    """The Kunpeng patch ships AArch64 code only, so elsewhere optimized builds stock.

    The fallback must still be honest: it reuses the base builder, succeeds, and
    writes build_variant.json that marks the tuned paths as not effective on this
    architecture.  The base builder itself clones and compiles, so it is stubbed
    here; this test only observes the fallback contract.
    """

    if platform.machine().lower() in {"aarch64", "arm64"}:
        pytest.skip("zstd optimized runs the real aarch64 build on this host")

    case_dir = ROOT / "software" / "BaseLibsAndAcceleration" / "zstd"
    case = tmp_path / "case"
    builders = case / "scripts" / "builders"
    builders.mkdir(parents=True)
    shutil.copy2(case_dir / "scripts" / "common.sh", case / "scripts" / "common.sh")
    shutil.copy2(
        case_dir / "scripts" / "builders" / "optimized.sh", builders / "optimized.sh"
    )
    (builders / "base.sh").write_text(
        "#!/usr/bin/env bash\n"
        'source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"\n'
        "check_architecture() { return 0; }\n"
        'build_zstd_base() { mkdir -p "${RESULTS_DIR}"; }\n',
        encoding="utf-8",
    )

    work_dir = tmp_path / "work"
    result_dir = tmp_path / "results"
    completed = subprocess.run(
        [
            "bash", "-c", 'source "$1"; build_zstd_optimized', "bash",
            str(builders / "optimized.sh"),
        ],
        env={
            **os.environ,
            "PERF_VARIANT": "optimized",
            "EXPECTED_ARCH": platform.machine(),
            "PERF_RUN_ID": "unit-run",
            "PERF_WORK_DIR": str(work_dir),
            "RESULTS_DIR": str(result_dir),
        },
        capture_output=True,
        text=True,
        check=False,
    )
    assert completed.returncode == 0, completed.stdout + completed.stderr
    assert "AArch64 assembly only" in completed.stdout
    payload = json.loads((result_dir / "build_variant.json").read_text(encoding="utf-8"))
    arch = platform.machine().lower()
    assert payload["variant"] == "optimized"
    assert payload["software"] == "zstd"
    assert payload["version"] == "1.5.7"
    assert payload["architecture"] == ("x86_64" if arch in {"x86_64", "amd64"} else arch)
    assert payload["run_id"] == "unit-run"
    assert payload["source"]["mode"] == "upstream-stock"
    assert payload["optimization"]["kind"] == "none-on-this-architecture"
    assert payload["optimization"]["tuned_paths_effective"] is False
    assert "upstream stock source" in payload["optimization"]["reason"]
    assert payload["parameters"]["variant"] == "optimized"


@pytest.mark.parametrize("software", ["lz4", "snappy", "zstd"])
def test_compression_standalone_rejects_unknown_variant(software):
    script = ROOT / "software" / "BaseLibsAndAcceleration" / software / f"{software}_test.sh"
    completed = subprocess.run(
        ["bash", str(script), "--variant", "unknown"],
        capture_output=True,
        text=True,
        check=False,
    )
    assert completed.returncode == 10
    assert "invalid build variant" in completed.stdout


@pytest.mark.parametrize("software,version", [
    ("lz4", "1.9.4"), ("snappy", "1.2.2"), ("zstd", "1.5.7"),
])
@pytest.mark.parametrize("variant", ["base", "optimized"])
def test_compression_default_results_are_separated(software, version, variant, tmp_path):
    common = ROOT / "software" / "BaseLibsAndAcceleration" / software / "scripts" / "common.sh"
    completed = subprocess.run(
        [
            "bash", "-c", 'source "$1"; configure_runtime_paths; printf "%s\\n" "$RESULTS_DIR"',
            "bash", str(common),
        ],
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
    suffix = f"/{version}/optimized/unit-test" if variant == "optimized" else f"/{version}/unit-test"
    assert completed.stdout.strip().endswith(suffix)

LZ4_PATCH = ROOT / "software/BaseLibsAndAcceleration/lz4/fixtures/kunpeng_lz4_v1.0.patch"


def test_lz4_optimized_patch_is_pinned():
    case, errors = validate_case(ROOT / "software/BaseLibsAndAcceleration/lz4/case.yaml", ROOT)
    assert errors == []
    assert case is not None
    assert LZ4_PATCH.stat().st_size == 31360
    assert hashlib.sha256(LZ4_PATCH.read_bytes()).hexdigest() == (
        "3ed18233f1595f40814ea87d35af61959b8fd9488fe9883be8d1a1ec9e4fa170"
    )
    builder = (ROOT / "software/BaseLibsAndAcceleration/lz4/scripts/builders/optimized.sh").read_text()
    assert "AArch64-only" in builder
    assert "patch -d" in builder
    assert "3ed18233f1595f40814ea87d35af61959b8fd9488fe9883be8d1a1ec9e4fa170" in builder
