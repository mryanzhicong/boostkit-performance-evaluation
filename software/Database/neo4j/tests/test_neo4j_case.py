import sys
from pathlib import Path

import pytest

SCRIPTS = Path(__file__).resolve().parents[1] / "scripts"
sys.path.insert(0, str(SCRIPTS))
sys.path.insert(0, str(SCRIPTS / "results"))

from parse_benchmark import HEADER, SPECS, TCR, measurement, parse
from prepare import cpu_list, import_args


def write_csv(path, values):
    path.write_text("|".join(HEADER) + "\n" + "\n".join(values) + "\n")


def test_wall_clock_envelope_and_nonzero_result_codes(tmp_path):
    path = tmp_path / "round.csv"
    write_csv(path, [
        "LdbcQuery1|0|1000|40000|12|0",
        "LdbcShortQuery1PersonProfile|0|1002|1000|1|0",
    ])
    rate, count, values = measurement(path)
    assert count == 2
    assert rate == 50
    assert values == {"IC1": [40000], "IS1": [1000]}


def test_requires_microsecond_csv(tmp_path):
    path = tmp_path / "round.csv"
    path.write_text("|".join(HEADER).replace("MICROSECONDS", "MILLISECONDS"))
    with pytest.raises(ValueError, match="CSV header"):
        measurement(path)


@pytest.fixture
def rounds(tmp_path):
    for spec in SPECS:
        for load in TCR:
            for rep in range(1, 4):
                name = f"{spec}-x{load}-r{rep}"
                directory = tmp_path / name
                directory.mkdir()
                (directory / "exit-code.txt").write_text("0\n")
                (directory / "driver.log").write_text("Workload completed successfully\n")
                write_csv(directory / f"{name}-WARMUP--results_log.csv", ["LdbcQuery1|0|1000|999999|0|0"])
                write_csv(directory / f"{name}-results_log.csv", [f"LdbcQuery1|0|1000|{rep * 1000}|0|0"])
    return tmp_path


def test_aggregates_pooled_latency_and_reports_unobserved_operations(rounds):
    parsed = parse(rounds)
    group = "4C16G/x1"
    assert parsed["results"][f"{group}/IC1/mean"]["value"] == 2
    assert parsed["results"][f"{group}/IC1/p99"]["value"] == 3
    assert parsed["results"][f"{group}/throughput"]["value"] == pytest.approx((1000 + 500 + 1000 / 3) / 3)
    assert "IS1" in parsed["unobserved_operations"][group]
    assert parsed["parameters"]["measurement_scan"] == 30994


def test_missing_round_fails(rounds):
    (rounds / "4C16G-x1-r1").rename(rounds / "unexpected")
    with pytest.raises(ValueError, match="24 SF10 rounds"):
        parse(rounds)


def test_driver_failure_is_not_reported_as_a_result(rounds):
    (rounds / "4C16G-x1-r1" / "exit-code.txt").write_text("124\n")
    with pytest.raises(ValueError, match="did not complete"):
        parse(rounds)


def test_topology_list_and_reject_modified_import_arguments(tmp_path):
    assert cpu_list("0-2,8,11-12") == {0, 1, 2, 8, 11, 12}
    path = tmp_path / "import.sh"
    path.write_text("neo4j-admin import --id-type=INTEGER --nodes=Person=/tmp/foreign --delimiter '|'")
    with pytest.raises(ValueError, match="unexpected upstream"):
        import_args(path)
