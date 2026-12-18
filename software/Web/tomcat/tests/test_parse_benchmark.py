import hashlib
import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts" / "results"))
from parse_benchmark import parse


def ab_output(concurrency, requests):
    return f"""Document Length:        1024 bytes
Concurrency Level:      {concurrency}
Complete requests:      {requests}
Failed requests:        0
Keep-Alive requests:    {requests}
Requests per second:    4000.12 [#/sec] (mean)

Percentage of the requests served within a certain time (ms)
  50%      1
  95%      3
  99%      6
"""


@pytest.fixture
def results(tmp_path):
    logs = tmp_path / "ab"
    logs.mkdir()
    for concurrency in (1, 32):
        (logs / f"warmup-c{concurrency}.log").write_text(ab_output(concurrency, 2000))
        (logs / f"formal-c{concurrency}.log").write_text(ab_output(concurrency, 20000))
    (tmp_path / "payload-sha256.txt").write_text(hashlib.sha256(b"0123456789abcdef" * 64).hexdigest())
    (tmp_path / "runtime-packages.txt").write_text("java-17-openjdk-headless 17.0.21\nhttpd-tools 2.4.58\n")
    return tmp_path


def test_parses_both_scenarios(results):
    result = parse(results, "formal", 2000, 20000)
    assert result["parameters"]["concurrency"] == [1, 32]
    assert len(result["results"]) == 8
    assert result["results"]["c32/throughput"] == {
        "value": 4000.12, "unit": "req/s", "group": "HTTP GET c=32", "direction": "higher_is_better",
    }
    assert result["results"]["c1/p99"]["value"] == 6
    assert result["results"]["c1/p99"]["direction"] == "lower_is_better"


@pytest.mark.parametrize(("before", "after"), [
    ("Failed requests:        0", "Failed requests:        1"),
    ("Keep-Alive requests:    20000", "Keep-Alive requests:    0"),
    ("Complete requests:      20000", "Complete requests:      19999"),
    ("  99%      6", "  99%      0"),
    ("  99%      6", "  99%      6\n  99%      7"),
    ("  99%      6", ""),
    ("4000.12", "NaN"),
    ("Document Length:", "Non-2xx responses: 1\nDocument Length:"),
])
def test_rejects_invalid_measurement(results, before, after):
    log = results / "ab" / "formal-c32.log"
    log.write_text(log.read_text().replace(before, after))
    with pytest.raises(ValueError):
        parse(results, "formal", 2000, 20000)


def test_requires_complete_matrix(results):
    (results / "ab" / "formal-c32.log").unlink()
    with pytest.raises(ValueError, match="expected four"):
        parse(results, "formal", 2000, 20000)
