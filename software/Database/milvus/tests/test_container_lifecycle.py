"""Static contract tests for the Milvus container lifecycle scripts."""

from __future__ import annotations

from pathlib import Path

CASE_ROOT = Path(__file__).resolve().parents[1]
COMMON = (CASE_ROOT / "scripts" / "common.sh").read_text(encoding="utf-8")
START = (CASE_ROOT / "scripts" / "stages" / "start.sh").read_text(encoding="utf-8")
TEST = (CASE_ROOT / "scripts" / "stages" / "test.sh").read_text(encoding="utf-8")
STOP = (CASE_ROOT / "scripts" / "stages" / "stop.sh").read_text(encoding="utf-8")


def test_container_is_limited_and_labelled():
    assert '--cpus "${MILVUS_CPU_COUNT}"' in COMMON
    assert '--memory "${MILVUS_MEMORY_LIMIT}"' in COMMON
    assert 'boostkit.milvus.run-id=${PERF_RUN_ID}' in COMMON
    assert 'boostkit.milvus.case=${CASE_NAME}' in COMMON


def test_container_name_is_scoped_to_run_and_architecture():
    assert 'MILVUS_CONTAINER_NAME="boostkit-${CASE_NAME}-${EXPECTED_ARCH}-${PERF_RUN_ID,,}"' in COMMON


def test_service_port_is_published_on_loopback_only():
    assert '--publish "127.0.0.1:${MILVUS_SERVICE_PORT}:19530"' in COMMON


def test_image_build_pins_base_image_and_runtime_archive():
    assert "milvus-%s-%s-runtime.tar.gz" in COMMON
    assert '--build-arg "BASE_IMAGE=${base_image}"' in COMMON
    assert "openEuler-22.03-LTS-SP4" in COMMON


def test_removal_requires_ownership_label():
    assert "refusing to remove container without this task's ownership label" in COMMON


def test_start_waits_for_health_and_records_container_info():
    assert "wait_for_milvus_health" in START
    assert "container-info.txt" in START


def test_test_stage_runs_pinned_client_and_validates():
    assert "MILVUS_VENV_PYTHON" in TEST
    assert "run_benchmark.py" in TEST
    assert "parse_benchmark.py" in TEST
    assert "--recall-target 0.95" in TEST


def test_stop_stage_removes_container_and_image():
    assert "remove_milvus_container" in STOP
    assert "remove_milvus_image" in STOP


def test_both_indexes_are_measured_in_one_run():
    assert 'MILVUS_INDEX_TYPES="${MILVUS_INDEX_TYPES:-HNSW,SCANN}"' in COMMON
    assert "MILVUS_HNSW_INDEX_PARAMS" in COMMON
    assert "MILVUS_SCANN_INDEX_PARAMS" in COMMON
    assert "milvus_index_configs_json()" in COMMON
    assert "--index-configs" in TEST
    assert "--expected-indexes" in TEST
    assert "index_types=" in START

