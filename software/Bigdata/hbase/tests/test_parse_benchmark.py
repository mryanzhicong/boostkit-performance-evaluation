"""Ensure PerformanceEvaluation output becomes a complete HBase metric set."""

from __future__ import annotations

import importlib.util
from pathlib import Path

import pytest

SCRIPT = Path(__file__).resolve().parents[1] / "scripts/results/parse_benchmark.py"
SPEC = importlib.util.spec_from_file_location("hbase_parse_benchmark", SCRIPT)
assert SPEC and SPEC.loader
MODULE = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(MODULE)

WRITE = """===== randomWrite =====
2026-01-01 INFO mapreduce.Job:  map 100% reduce 0%
Elapsed time in milliseconds=25040
Row count=2097152
"""


def read_section(round_tag: str | int, tps: float, latency: float) -> str:
    return f"""
===== randomRead round {round_tag} =====
[RandomReadTest duration ]   Min: 199453ms   Max: 209255ms   Avg: 203626ms
[ Avg latency (us)]   {latency}
[ Avg TPS/QPS]        {tps}    row per second
"""


def raw(rounds: int = 4) -> str:
    sections = []
    for index in range(1, rounds + 1):
        if index == 1:
            sections.append(read_section("warmup", 10000.0, 9999.0))
        else:
            sections.append(read_section(index, 40000.0 + index, 190.0 + index))
    return WRITE + "".join(sections)


def test_extracts_three_metrics_excluding_warmup() -> None:
    result = MODULE.build_result(raw(), 4, 2, 16, 8, 100000)
    assert set(result["results"]) == {
        "pe-randomWrite/throughput", "pe-randomRead/throughput",
        "pe-randomRead/avg_latency",
    }
    assert result["results"]["pe-randomWrite/throughput"]["value"] == pytest.approx(83752.0, rel=1e-3)
    # Measured rounds are 2, 3, 4 -> median is 40003.0 and 193 us (warmup excluded).
    assert result["results"]["pe-randomRead/throughput"]["value"] == 40003.0
    assert result["results"]["pe-randomRead/avg_latency"]["value"] == pytest.approx(0.193, abs=1e-4)
    assert result["parameters"]["presplit_regions"] == 16
    assert result["parameters"]["rounds"] == 4
    assert result["parameters"]["warmup_rounds"] == 1
    assert result["parameters"]["measured_rounds"] == 3


def test_does_not_use_the_duration_average_as_throughput() -> None:
    result = MODULE.build_result(raw(), 4, 2, 16, 8, 100000)
    assert result["results"]["pe-randomRead/throughput"]["value"] != 203626


def test_rejects_missing_read_or_warmup_round() -> None:
    with pytest.raises(ValueError):
        MODULE.build_result(raw(rounds=3), 4, 2, 16, 8, 100000)
    without_warmup = WRITE + "".join(
        read_section(index, 40000.0 + index, 190.0 + index) for index in range(1, 5)
    )
    with pytest.raises(ValueError):
        MODULE.build_result(without_warmup, 4, 2, 16, 8, 100000)


def test_uses_the_driver_summary_after_per_map_summaries() -> None:
    per_map = "".join(
        f"\t\tElapsed time in milliseconds={elapsed}\n\t\tRow count=524288\n"
        for elapsed in (5761, 5511, 5693, 5800)
    )
    driver = "\t\tElapsed time in milliseconds=22765\n\t\tRow count=2097152\n"
    write = "===== randomWrite =====\n" + per_map + driver
    result = MODULE.build_result(write + raw()[len(WRITE):], 4, 2, 16, 8, 100000)
    assert result["results"]["pe-randomWrite/throughput"]["value"] == pytest.approx(
        2097152 / 22.765, rel=1e-6
    )


@pytest.mark.parametrize("body", [
    WRITE.replace("Row count=2097152", ""),
    WRITE.replace("Elapsed time in milliseconds=25040", ""),
    WRITE.replace("2097152", "0"),
])
def test_rejects_incomplete_write_output(body: str) -> None:
    with pytest.raises(ValueError):
        MODULE.build_result(body + raw()[len(WRITE):], 4, 2, 16, 8, 100000)


def test_rejects_zero_read_metrics() -> None:
    bad = WRITE + read_section("warmup", 10000.0, 500.0) + "".join(
        read_section(index, 0.0 if index == 2 else 40000.0 + index, 190.0)
        for index in range(2, 5)
    )
    with pytest.raises(ValueError):
        MODULE.build_result(bad, 4, 2, 16, 8, 100000)


def test_rejects_fewer_than_two_rounds() -> None:
    with pytest.raises(ValueError):
        MODULE.build_result(raw(), 1, 2, 16, 8, 100000)
