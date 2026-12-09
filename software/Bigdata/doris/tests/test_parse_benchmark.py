"""Ensure Doris end-to-end timings become a complete TPC-H metric set."""

from __future__ import annotations

import importlib.util
from pathlib import Path

import pytest

SCRIPT = Path(__file__).resolve().parents[1] / "scripts/results/parse_benchmark.py"
SPEC = importlib.util.spec_from_file_location("doris_parse_benchmark", SCRIPT)
assert SPEC and SPEC.loader
MODULE = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(MODULE)

HEADER = "round,query,wall_ms\n"


def csv_text(rounds: int = 4, warmup_penalty: float = 5000.0) -> str:
    lines = [HEADER.strip()]
    for round_number in range(1, rounds + 1):
        round_tag = "warmup" if round_number == 1 else str(round_number)
        offset = warmup_penalty if round_number == 1 else float(round_number)
        for query in range(1, 23):
            lines.append(f"{round_tag},{query},{50.0 + query + offset}")
    return "\n".join(lines) + "\n"


def write(tmp_path: Path, text: str) -> Path:
    path = tmp_path / "tpch_wall.csv"
    path.write_text(text, encoding="utf-8")
    return path


def test_builds_total_and_per_query_medians_excluding_warmup(tmp_path: Path) -> None:
    rows = MODULE.read_rows(write(tmp_path, csv_text()))
    result = MODULE.build_result(rows, 4, 1, 32, 107374182400)
    assert len(result["results"]) == 23
    assert result["results"]["tpch-22-total/total_time"]["unit"] == "s"
    # Measured rounds are 2, 3, 4 -> median offset is 3.0, warmup (+5000) excluded.
    assert result["results"]["tpch-q01/duration_ms"]["value"] == 54.0
    assert result["results"]["tpch-q01/duration_ms"]["direction"] == "lower_is_better"
    assert result["parameters"]["parallel_pipeline_task_num"] == 32
    assert result["parameters"]["replication_num"] == 1
    assert result["parameters"]["rounds"] == 4
    assert result["parameters"]["warmup_rounds"] == 1
    assert result["parameters"]["measured_rounds"] == 3


def test_total_is_the_median_of_measured_round_sums(tmp_path: Path) -> None:
    rows = MODULE.read_rows(write(tmp_path, csv_text()))
    result = MODULE.build_result(rows, 4, 1, 32, 1)
    expected = sum(50.0 + query + 3.0 for query in range(1, 23)) / 1000.0
    assert result["results"]["tpch-22-total/total_time"]["value"] == round(expected, 3)


def test_rejects_missing_warmup_or_queries(tmp_path: Path) -> None:
    text = "\n".join(line for line in csv_text().splitlines() if not line.startswith("2,7,")) + "\n"
    rows = MODULE.read_rows(write(tmp_path, text))
    with pytest.raises(ValueError):
        MODULE.build_result(rows, 4, 1, 32, 1)

    no_warmup = "\n".join(line for line in csv_text().splitlines() if not line.startswith("warmup,")) + "\n"
    rows_no_warmup = MODULE.read_rows(write(tmp_path, no_warmup))
    with pytest.raises(ValueError):
        MODULE.build_result(rows_no_warmup, 4, 1, 32, 1)


def test_rejects_duplicate_rows(tmp_path: Path) -> None:
    text = csv_text() + "2,1,10.0\n"
    with pytest.raises(ValueError):
        MODULE.read_rows(write(tmp_path, text))


@pytest.mark.parametrize("bad", ["2,1,0", "2,1,nan", "2,23,10", "x,1,10"])
def test_rejects_invalid_rows(tmp_path: Path, bad: str) -> None:
    text = "\n".join(line for line in csv_text().splitlines() if not line.startswith("2,1,")) + "\n" + bad + "\n"
    with pytest.raises(ValueError):
        MODULE.read_rows(write(tmp_path, text))


def test_rejects_fewer_than_two_rounds(tmp_path: Path) -> None:
    rows = MODULE.read_rows(write(tmp_path, csv_text()))
    with pytest.raises(ValueError):
        MODULE.build_result(rows, 1, 1, 32, 1)
