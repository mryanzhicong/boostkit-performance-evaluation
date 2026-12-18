import hashlib
import json
import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts" / "results"))
from parse_benchmark import parse


def bombardier_output(concurrency, requests):
    return {
        "spec": {
            "numberOfConnections": concurrency, "numberOfRequests": requests,
            "testType": "number-of-requests", "method": "GET", "client": "net/http.v1",
            "url": "http://127.0.0.1:8080/benchmark/payload", "timeoutSeconds": 10,
        },
        "result": {
            "timeTakenSeconds": 5, "req2xx": requests,
            "req1xx": 0, "req3xx": 0, "req4xx": 0, "req5xx": 0, "others": 0,
            "latency": {"percentiles": {"50": 1000, "95": 3000, "99": 6000}},
        },
    }


@pytest.fixture
def results(tmp_path):
    logs = tmp_path / "bombardier"
    logs.mkdir()
    for concurrency in (1, 32):
        (logs / f"warmup-c{concurrency}.json").write_text(json.dumps(bombardier_output(concurrency, 2000)))
        (logs / f"formal-c{concurrency}.json").write_text(json.dumps(bombardier_output(concurrency, 20000)))
    (tmp_path / "payload-sha256.txt").write_text(hashlib.sha256(b"0123456789abcdef" * 64).hexdigest())
    (tmp_path / "runtime-packages.txt").write_text("java-17-openjdk-headless 17.0.21\n")
    return tmp_path


def test_parses_both_scenarios(results):
    parsed = parse(results, "formal", 2000, 20000)
    assert parsed["parameters"]["concurrency"] == [1, 32]
    assert parsed["parameters"]["http_version"] == "1.1"
    assert len(parsed["results"]) == 8
    assert parsed["results"]["c32/throughput"] == {
        "value": 4000, "unit": "req/s", "group": "HTTP GET c=32", "direction": "higher_is_better",
    }
    assert parsed["results"]["c1/p99"]["value"] == 6
    assert parsed["results"]["c1/p99"]["direction"] == "lower_is_better"


@pytest.mark.parametrize(("section", "key", "value"), [
    ("result", "req4xx", 1),
    ("result", "req2xx", 19999),
    ("result", "others", 1),
    ("result", "timeTakenSeconds", float("nan")),
    ("result", "timeTakenSeconds", 0),
    ("result", "latency", {"percentiles": {"50": 0, "95": 3, "99": 2}}),
    ("result", "latency", {"percentiles": {"50": 0, "95": 3}}),
    ("spec", "client", "net/http.v2"),
    ("spec", "numberOfConnections", 16),
])
def test_rejects_invalid_measurement(results, section, key, value):
    log = results / "bombardier" / "formal-c32.json"
    payload = json.loads(log.read_text())
    payload[section][key] = value
    log.write_text(json.dumps(payload))
    with pytest.raises((ValueError, KeyError)):
        parse(results, "formal", 2000, 20000)


def test_rejects_duplicate_output_fields(results):
    log = results / "bombardier" / "formal-c32.json"
    log.write_text(log.read_text().replace('"req2xx": 20000', '"req2xx": 20000, "req2xx": 20000'))
    with pytest.raises(ValueError, match="duplicate"):
        parse(results, "formal", 2000, 20000)


def test_requires_complete_matrix(results):
    (results / "bombardier" / "formal-c32.json").unlink()
    with pytest.raises(ValueError, match="expected four"):
        parse(results, "formal", 2000, 20000)
