"""Contract tests for the LZ4 optimized x86_64 stock fallback."""

from __future__ import annotations

import json
import os
import subprocess
from pathlib import Path

CASE_DIR = Path(__file__).resolve().parents[1]
OPTIMIZED = CASE_DIR / "scripts" / "builders" / "optimized.sh"


def test_optimized_variant_builds_the_upstream_stock_source_off_aarch64(tmp_path: Path) -> None:
    """A non-aarch64 target builds stock and marks the tuning as not effective."""
    environment = {
        **os.environ,
        "PATH": "/usr/local/bin:/usr/bin:/bin",
        "PERF_WORK_DIR": str(tmp_path / "work"),
        "RESULTS_DIR": str(tmp_path / "results"),
        "PERF_RUN_ID": "test-run",
        "SOFTWARE_VERSION": "1.9.4",
        "EXPECTED_ARCH": "x86_64",
    }
    # The fallback reuses the base builder, so stubbing it keeps this test
    # offline while still exercising the notice and the provenance document.
    # Call the optimized builder directly: the dispatch layer re-sources
    # base.sh, which would replace the stub below.
    script = (
        f"source {OPTIMIZED}; "
        "build_lz4_base() { log 'stub: upstream stock build'; return 0; }; "
        "PERF_VARIANT=optimized; build_lz4_optimized"
    )
    result = subprocess.run(
        ["bash", "--noprofile", "--norc", "-c", script],
        env=environment,
        capture_output=True,
        text=True,
        check=False,
    )
    assert result.returncode == 0, result.stdout + result.stderr
    assert "NOTICE:" in result.stdout
    assert "AArch64-only" in result.stdout
    assert "stub: upstream stock build" in result.stdout

    document = json.loads((tmp_path / "results" / "build_variant.json").read_text(encoding="utf-8"))
    assert document["variant"] == "optimized"
    assert document["software"] == "lz4"
    assert document["version"] == "1.9.4"
    assert document["architecture"] == "x86_64"
    assert document["run_id"] == "test-run"
    assert document["source"]["mode"] == "upstream-stock"
    assert document["optimization"]["tuned_paths_effective"] is False
    assert "arm_neon.h" in document["optimization"]["reason"]
    assert document["parameters"]["patched"] is False
