#!/usr/bin/env python3
from __future__ import annotations

import json
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts" / "results"))
import parse_benchmark  # noqa: E402


def sample(rows: list[tuple[int, float, float, float, float, float, float]]) -> str:
    lines = [
        "L     Beamwidth           QPS    Mean Latency     99.9 Latency      Mean IOs      CPU (s)     Recall@10",
    ]
    for L, beam, qps, mean, p999, ios, cpu, recall in rows:
        lines.append(
            f"{L:>6}{beam:>12.0f}{qps:>16.4f}{mean:>16.4f}{p999:>16.4f}"
            f"{ios:>16.4f}{cpu:>16.4f}{recall:>16.4f}"
        )
    return "\n".join(lines) + "\n"


def default_rows() -> list[tuple[int, float, float, float, float, float, float]]:
    return [
        (10, 2, 1000.0, 8.0, 20.0, 1.0, 40.0, 95.0),
        (20, 2, 900.0, 8.9, 21.0, 1.1, 41.0, 96.0),
        (30, 2, 800.0, 10.0, 22.0, 1.2, 42.0, 97.0),
        (40, 2, 700.0, 11.4, 23.0, 1.3, 43.0, 98.0),
        (50, 2, 600.0, 13.3, 24.0, 1.4, 44.0, 99.0),
        (100, 2, 300.0, 26.6, 30.0, 1.5, 45.0, 99.5),
    ]


class ParserTest(unittest.TestCase):
    def run_parser(self, rows: list[tuple[int, float, float, float, float, float, float]],
                   reps: int = 5) -> dict:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            runs = root / "runs"
            runs.mkdir()
            (runs / "warmup.log").write_text(sample(rows), encoding="utf-8")
            for index in range(1, reps + 1):
                (runs / f"rep{index}.log").write_text(sample(rows), encoding="utf-8")
            output = root / "benchmark_result.json"
            raw = root / "raw-output.log"
            old = sys.argv
            sys.argv = [
                "parse_benchmark.py",
                "--runs-dir", str(runs),
                "--output", str(output),
                "--raw-output", str(raw),
                "--version", "0.7.0",
                "--architecture", "aarch64",
                "--run-id", "test-run",
                "--variant", "base",
                "--reps", str(reps),
                "--warmups", "1",
            ]
            try:
                parse_benchmark.main()
            finally:
                sys.argv = old
            return json.loads(output.read_text(encoding="utf-8"))

    def test_valid_run_reports_six_ladders(self) -> None:
        payload = self.run_parser(default_rows())
        self.assertEqual(len(payload["results"]), 36)
        self.assertEqual(len(payload["metrics"]), 36)
        self.assertEqual(len(payload["summary"]), 6)
        first = payload["results"][0]
        self.assertEqual(first["source_name"], "L10_QPS")
        self.assertEqual(first["value"], 1000.0)
        self.assertEqual(first["statistics"]["median"], 1000.0)

    def test_short_ladder_is_rejected(self) -> None:
        rows = default_rows()[:-1]
        with self.assertRaises(RuntimeError):
            self.run_parser(rows)

    def test_recall_above_100_is_rejected(self) -> None:
        rows = default_rows()
        rows[0] = (*rows[0][:7], 100.1)
        with self.assertRaises(RuntimeError):
            self.run_parser(rows)

    def test_duplicate_ladder_is_rejected(self) -> None:
        rows = default_rows()
        rows[-1] = (50, *rows[-1][1:])
        with self.assertRaises(RuntimeError):
            self.run_parser(rows)

    def test_fewer_than_five_reps_is_rejected(self) -> None:
        with self.assertRaises(SystemExit):
            self.run_parser(default_rows(), reps=4)


if __name__ == "__main__":
    unittest.main()
