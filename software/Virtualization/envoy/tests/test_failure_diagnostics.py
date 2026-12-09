"""Keep Envoy failure evidence without changing benchmark validity rules."""

import json
import os
import runpy
import subprocess
from pathlib import Path

import pytest

ENVOY_DIR = Path(__file__).resolve().parents[1]


def test_k6_logs_failed_response_and_still_rejects_failed_summary(
    tmp_path: Path,
) -> None:
    module = runpy.run_path(str(ENVOY_DIR / "scripts/results/run_k6_benchmark.py"))
    script = module["SCRIPT"]
    assert "response.status < 200 || response.status >= 400" in script
    assert "response.error_code" in script
    assert "response.error" in script
    summary = tmp_path / "summary.json"
    summary.write_text(
        json.dumps(
            {
                "metrics": {
                    "http_reqs": {"count": 118187, "rate": 5908.27},
                    "http_req_duration": {"avg": 1.96, "p(95)": 4.67},
                    "http_req_failed": {"rate": 1 / 118187},
                }
            }
        ),
        encoding="utf-8",
    )
    with pytest.raises(RuntimeError, match="non-zero http_req_failed rate"):
        module["parse_summary"](summary, "reverse_proxy", "HTTPS reverse proxy")


def test_stop_preserves_envoy_process_logs(tmp_path: Path) -> None:
    work_dir = tmp_path / "work"
    runtime_dir = work_dir / "runtime"
    results_dir = tmp_path / "results"
    runtime_dir.mkdir(parents=True)
    for name in ("direct", "proxy", "backend"):
        (runtime_dir / f"{name}.log").write_text(
            f"{name} diagnostic\n", encoding="utf-8"
        )
    env = os.environ | {
        "PERF_WORK_DIR": str(work_dir),
        "RESULTS_DIR": str(results_dir),
        "PERF_RUN_ID": "diagnostic-test",
        "EXPECTED_ARCH": os.uname().machine,
        "TEST_SCRIPT": str(ENVOY_DIR / "scripts/stages/stop.sh"),
    }
    subprocess.run(
        ["bash", "-c", 'source "$TEST_SCRIPT"; stop_envoy_runtime'],
        env=env,
        check=True,
        capture_output=True,
        text=True,
    )
    assert not runtime_dir.exists()
    for name in ("direct", "proxy", "backend"):
        assert (results_dir / f"envoy-{name}.log").read_text(encoding="utf-8") == (
            f"{name} diagnostic\n"
        )


def test_optimized_build_isolates_the_aarch64_kae_tuning() -> None:
    source = (ENVOY_DIR / "scripts/builders/optimized.sh").read_text(encoding="utf-8")
    assert "envoy_optimized_is_aarch64" in source
    assert "envoy_optimized_stock_fallback" in source
    assert "build_envoy_base" in source
    assert "KAE acceleration is aarch64-only, this runner is" not in source


def test_optimized_stock_fallback_records_an_untuned_variant(tmp_path: Path) -> None:
    results = tmp_path / "results"
    results.mkdir()
    env = os.environ | {
        "PERF_VARIANT": "optimized",
        "PERF_WORK_DIR": str(tmp_path),
        "RESULTS_DIR": str(results),
        "EXPECTED_ARCH": "x86_64",
        "PERF_RUN_ID": "test-run",
        "SOFTWARE_VERSION": "1.38.6",
        "TEST_SCRIPT": str(ENVOY_DIR / "scripts/builders/dispatch.sh"),
    }
    completed = subprocess.run(
        ["bash", "-c",
         'source "$TEST_SCRIPT"; '
         "if envoy_optimized_is_aarch64; then echo arch-aarch64; else echo arch-other; fi; "
         "envoy_optimized_write_stock_variant"],
        env=env,
        capture_output=True,
        text=True,
        check=False,
    )
    assert completed.returncode == 0, completed.stdout + completed.stderr
    assert "arch-other" in completed.stdout
    payload = json.loads((results / "build_variant.json").read_text(encoding="utf-8"))
    assert payload["variant"] == "optimized"
    assert payload["architecture"] == "x86_64"
    assert payload["source"]["mode"] == "upstream-stock"
    assert payload["optimization"]["tuned_paths_effective"] is False


def test_standalone_variant_option_rejects_unknown_values() -> None:
    completed = subprocess.run(
        ["bash", str(ENVOY_DIR / "envoy_test.sh"), "--variant", "invalid"],
        capture_output=True,
        text=True,
        check=False,
    )
    assert completed.returncode == 10
    assert "invalid build variant" in completed.stdout
