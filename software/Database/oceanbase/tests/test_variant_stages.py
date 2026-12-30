"""Contract tests for the oceanbase variant-aware stage split."""

from __future__ import annotations

import hashlib
import importlib.util
import json
import os
import platform
import re
import shutil
import subprocess
import tempfile
from pathlib import Path

import pytest
import yaml

CASE_DIR = Path(__file__).resolve().parents[1]
SCRIPT_DIR = CASE_DIR / "scripts"
RESULTS_DIR = SCRIPT_DIR / "results"

_SPEC = importlib.util.spec_from_file_location(
    "oceanbase_benchmark_module", RESULTS_DIR / "benchmark_ob.py"
)
assert _SPEC is not None and _SPEC.loader is not None
benchmark_module = importlib.util.module_from_spec(_SPEC)
_SPEC.loader.exec_module(benchmark_module)


def test_case_yaml_stages_use_split_scripts() -> None:
    case = yaml.safe_load((CASE_DIR / "case.yaml").read_text(encoding="utf-8"))
    stages = case["execution"]["stages"]
    assert stages["build"] == {
        "script": "scripts/builders/dispatch.sh",
        "function": "build_oceanbase",
    }
    assert stages["start"] == {
        "script": "scripts/stages/start.sh",
        "function": "start_oceanbase_service",
    }
    assert stages["test"] == {
        "script": "scripts/stages/test.sh",
        "function": "run_oceanbase_benchmarks",
    }
    assert stages["stop"] == {
        "script": "scripts/stages/stop.sh",
        "function": "stop_oceanbase_service",
    }
    build_variant = case["outputs"]["build_variant"]
    assert build_variant["path"] == "build_variant.json"
    assert build_variant["stage"] == "build"
    assert build_variant["required"] is True


def test_stage_scripts_do_not_depend_on_builder_only_functions() -> None:
    """Framework stages run standalone; they must not call builder-only helpers."""
    builder_functions: set[str] = set()
    for builder in sorted((SCRIPT_DIR / "builders").glob("*.sh")):
        builder_functions.update(
            re.findall(
                r"^([a-z_]+)\(\)", builder.read_text(encoding="utf-8"), re.MULTILINE
            )
        )
    assert builder_functions
    for stage in sorted((SCRIPT_DIR / "stages").glob("*.sh")):
        content = stage.read_text(encoding="utf-8")
        referenced = {
            name for name in builder_functions if re.search(rf"\b{name}\b", content)
        }
        assert not referenced, (
            f"{stage.name} references builder-only functions: {referenced}"
        )


PATCH_MANIFEST = CASE_DIR / "patches" / "SHA256SUMS"


def _copy_case(tmp_path: Path) -> Path:
    target = tmp_path / "case"
    shutil.copytree(
        CASE_DIR,
        target,
        ignore=shutil.ignore_patterns("__pycache__", ".pytest_cache"),
    )
    return target


def _runner_arch() -> str:
    machine = platform.machine().lower()
    return {"arm64": "aarch64", "amd64": "x86_64"}.get(machine, machine)


def test_vendored_patches_match_the_manifest() -> None:
    entries = []
    for line in PATCH_MANIFEST.read_text(encoding="utf-8").splitlines():
        fields = line.split()
        if len(fields) == 2:
            entries.append((fields[0], fields[1]))
    assert len(entries) == 4
    for expected, name in entries:
        patch = CASE_DIR / "patches" / name
        assert patch.is_file(), name
        assert hashlib.sha256(patch.read_bytes()).hexdigest() == expected, name


def test_optimized_builder_compiles_patched_source_and_reuses_deployment() -> None:
    optimized = (SCRIPT_DIR / "builders" / "optimized.sh").read_text(encoding="utf-8")
    base = (SCRIPT_DIR / "builders" / "base.sh").read_text(encoding="utf-8")
    assert "build_oceanbase_optimized" in optimized
    # The base builder is reachable only from the non-aarch64 stock fallback.
    assert "build_oceanbase_base || return $?" in optimized
    assert 'source "${SCRIPT_DIR}/scripts/builders/base.sh"' in optimized
    assert "deploy_oceanbase_demo" in optimized
    assert "finalize_oceanbase_deployment" in optimized
    assert "deploy_oceanbase_demo() {" in base
    assert "finalize_oceanbase_deployment() {" in base
    assert "deploy_oceanbase_demo || return $?" in base
    assert "finalize_oceanbase_deployment || return $?" in base


def test_optimized_build_uses_the_stock_build_off_aarch64(tmp_path: Path) -> None:
    """A non-AArch64 target deploys the official OceanBase build, not the patches."""
    work = tmp_path / "work"
    results = tmp_path / "results"
    script = (
        'uname() { printf "x86_64\\n"; }\n'
        'source "$1"\n'
        'initialize_runtime() { mkdir -p "$RESULTS_DIR"; }\n'
        'build_oceanbase_base() { log_message "stub: official upstream OceanBase"; return 0; }\n'
        "PERF_VARIANT=optimized build_oceanbase_optimized\n"
    )
    result = subprocess.run(
        ["bash", "-c", script, "bash", str(CASE_DIR / "scripts" / "builders" / "optimized.sh")],
        env={
            **os.environ,
            "PERF_VARIANT": "optimized",
            "EXPECTED_ARCH": "x86_64",
            "PERF_RUN_ID": "test-run",
            "PERF_WORK_DIR": str(work),
            "RESULTS_DIR": str(results),
        },
        capture_output=True,
        text=True,
        check=False,
    )
    assert result.returncode == 0, result.stdout + result.stderr
    assert "AArch64-only" in result.stdout
    assert "stub: official upstream OceanBase" in result.stdout
    payload = json.loads((results / "build_variant.json").read_text(encoding="utf-8"))
    assert payload["variant"] == "optimized"
    assert payload["architecture"] == "x86_64"
    assert payload["source"]["mode"] == "upstream-stock"
    assert payload["optimization"]["tuned_paths_effective"] is False


def test_optimized_build_fails_before_network_without_patch_inputs(tmp_path: Path) -> None:
    case = _copy_case(tmp_path)
    shutil.rmtree(case / "patches")
    with tempfile.TemporaryDirectory(prefix="ob-") as short_dir:
        work = Path(short_dir) / "work"
        results = Path(short_dir) / "results"
        result = subprocess.run(
            [
                "bash",
                "-c",
                'source "$1"; oceanbase_optimized_is_aarch64() { return 0; }; build_oceanbase_optimized',
                "bash",
                str(case / "scripts" / "builders" / "optimized.sh"),
            ],
            env={
                **os.environ,
                "PERF_VARIANT": "optimized",
                "PERF_RUN_ID": "patch-test",
                "EXPECTED_ARCH": _runner_arch(),
                "PERF_WORK_DIR": str(work),
                "RESULTS_DIR": str(results),
            },
            capture_output=True,
            text=True,
            check=False,
        )
        assert result.returncode == 30
        assert "missing BoostKit patch manifest" in result.stdout
        assert not (work / "ob").exists()
        assert not (results / "build_variant.json").exists()


def test_optimized_build_variant_keeps_workload_parameters_arch_independent(
    tmp_path: Path,
) -> None:
    case = _copy_case(tmp_path)
    work = tmp_path / "work"
    results = tmp_path / "results"
    (work / "optimized").mkdir(parents=True)
    (work / "optimized" / "observer").write_bytes(b"patched-observer")
    results.mkdir()
    (results / "optimized-observer-version.txt").write_text(
        "observer (OceanBase_CE 4.2.5.6) (4.2.5.6-test)\n", encoding="utf-8"
    )
    result = subprocess.run(
        [
            "bash",
            "-c",
            'source "$1"; configure_runtime_paths; oceanbase_write_build_variant',
            "bash",
            str(case / "scripts" / "builders" / "optimized.sh"),
        ],
        env={
            **os.environ,
            "PERF_VARIANT": "optimized",
            "PERF_RUN_ID": "variant-test",
            "PERF_WORK_DIR": str(work),
            "RESULTS_DIR": str(results),
            "PERF_ACTUAL_VERSION_FILE": str(results / "actual-version.txt"),
        },
        capture_output=True,
        text=True,
        check=False,
    )
    assert result.returncode == 0, result.stdout + result.stderr
    payload = json.loads((results / "build_variant.json").read_text(encoding="utf-8"))
    assert payload["variant"] == "optimized"
    assert payload["parameters"] == {"variant": "optimized"}
    provenance = payload["provenance"]
    assert provenance["source_tag"] == "v4.2.5_CE_BP6"
    assert provenance["source_commit"] == "69711158c2c965d735f9513257aaccab8b921834"
    assert len(provenance["patches"]) == 4
    assert provenance["tenant_parameters"] == {"log_apply_thread_factor": "1"}


def test_standalone_variant_option_rejects_unknown_values() -> None:
    result = subprocess.run(
        ["bash", str(CASE_DIR / "oceanbase_test.sh"), "--variant", "invalid"],
        capture_output=True,
        text=True,
        check=False,
    )
    assert result.returncode == 10
    assert "invalid build variant" in result.stdout


def _run_faked_main(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch, architecture: str
) -> dict:
    bin_dir = tmp_path / "bin"
    bin_dir.mkdir(parents=True, exist_ok=True)
    sysbench = bin_dir / "sysbench"
    sysbench.write_text(
        "#!/bin/sh\n"
        "printf '%s\\n' \"$@\"\n"
        "case \" $* \" in *' run '*)\n"
        "printf '%s\\n' 'transactions: 600 (20.00 per sec.)' "
        "'queries: 3000 (100.00 per sec.)' 'avg: 2.50' "
        "'95th percentile: 4.00' ;; esac\n",
        encoding="utf-8",
    )
    sysbench.chmod(0o755)
    lua_dir = tmp_path / "lua"
    lua_dir.mkdir(parents=True, exist_ok=True)
    (lua_dir / "oltp_insert.lua").write_text("", encoding="utf-8")
    results_dir = tmp_path / f"results-{architecture}"

    monkeypatch.setattr(benchmark_module, "WORKLOADS", ("insert",))
    monkeypatch.setattr(benchmark_module, "THREADS", (64,))
    monkeypatch.setattr(
        benchmark_module.sys,
        "argv",
        [str(RESULTS_DIR / "benchmark_ob.py"), "--host", "127.0.0.1", "--port",
         "2883", "--user", "root@test#demo", "--database", "obtest",
         "--results-dir", str(results_dir)],
    )
    monkeypatch.setenv("SYSBENCH_BIN", str(sysbench))
    monkeypatch.setenv("SYSBENCH_LUA_DIR", str(lua_dir))
    monkeypatch.setenv("SOFTWARE_VERSION", "4.2.5.6")
    monkeypatch.setenv("OB_PROXY_VERSION", "4.3.6.1")
    monkeypatch.setenv("EXPECTED_ARCH", architecture)
    monkeypatch.setenv("PERF_VARIANT", "base")
    assert benchmark_module.main() == 0
    payload = json.loads(
        (results_dir / "results.json").read_text(encoding="utf-8")
    )
    return payload


def test_normalized_parameters_align_across_architectures(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    payloads = [
        _run_faked_main(tmp_path, monkeypatch, architecture)
        for architecture in ("x86_64", "aarch64")
    ]
    assert payloads[0]["variant"] == "base"
    assert len(payloads[0]["results"]) == 4
    assert payloads[0]["parameters"] == payloads[1]["parameters"]
    assert not any(
        "boostkit-perf" in json.dumps(payload["parameters"]) for payload in payloads
    )
