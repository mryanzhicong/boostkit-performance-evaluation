"""End-to-end tests for the two-profile fio repetition parser."""

from __future__ import annotations

import json
import os
import subprocess
import sys
from pathlib import Path

import pytest

CASE_DIR = Path(__file__).resolve().parents[1]
PARSER = CASE_DIR / "scripts" / "results" / "parse_benchmark.py"

RUNTIME = 600
REPS = 6
PROFILES = {
    "qd1": {"numjobs": 1, "iodepth": 1, "luns": 1},
    "qd128": {"numjobs": 4, "iodepth": 128, "luns": 4},
}


def report(
    *,
    job: str,
    version: str = "3.34",
    numjobs: int = 1,
    iodepth: int = 1,
    rw: str = "randrw",
    bs: int = 4096,
    errors: int = 0,
    duration_ms: int = RUNTIME * 1000,
    read_iops: str = "153k",
    write_iops: str = "65.9k",
    read_bw: str = "598",
    write_bw: str = "257",
    read_avg: str = "2318.74",
    write_avg: str = "2321.42",
    read_p99: str = "4817",
    write_p99: str = "4817",
    drop_write: bool = False,
) -> str:
    lines = [
        f"{job}: (g=0): rw={rw}, bs=(R) {bs}B-{bs}B, (W) {bs}B-{bs}B, (T) {bs}B-{bs}B, "
        f"ioengine=libaio, iodepth={iodepth}",
        f"fio-{version}",
        f"Starting {numjobs} thread" + ("" if numjobs == 1 else "s"),
        "",
        f"{job}: (groupid=0, jobs={numjobs}): err={errors:2d}: pid=1234: Sat Nov 28 03:56:20 2026",
        f"  read: IOPS={read_iops}, BW={read_bw}MiB/s (627MB/s)(4787MiB/{duration_ms}msec)",
        "    slat (nsec): min=458, max=2054.0k, avg=17612.77, stdev=50994.40",
        f"    clat (usec): min=42, max=10603, avg={read_avg}, stdev=760.97",
        "     lat (usec): min=115, max=10605, avg=2336.42, stdev=764.31",
        "    clat percentiles (usec):",
        "     |  1.00th=[  938],  5.00th=[ 1319], 10.00th=[ 1500], 20.00th=[ 1729],",
        "     | 30.00th=[ 1893], 40.00th=[ 2057], 50.00th=[ 2212], 60.00th=[ 2376],",
        "     | 70.00th=[ 2573], 80.00th=[ 2835], 90.00th=[ 3261], 95.00th=[ 3687],",
        f"     | 99.00th=[ {read_p99}], 99.50th=[ 5342], 99.90th=[ 6390], 99.95th=[ 6849],",
        "     | 99.99th=[ 7635]",
        "   bw (  KiB/s): min=381705, max=711592, per=100.00%, avg=612592.00, stdev=20751.89, samples=64",
        "   iops        : min=95424, max=177900, avg=153147.81, stdev=5188.03, samples=64",
    ]
    if not drop_write:
        lines += [
            f"  write: IOPS={write_iops}, BW={write_bw}MiB/s (270MB/s)(2060MiB/{duration_ms}msec); 0 zone resets",
            "    slat (nsec): min=477, max=1763.0k, avg=17906.61, stdev=51112.74",
            f"    clat (usec): min=116, max=10496, avg={write_avg}, stdev=761.83",
            "     lat (usec): min=128, max=10519, avg=2339.40, stdev=765.14",
            "    clat percentiles (usec):",
            "     |  1.00th=[  930],  5.00th=[ 1319], 10.00th=[ 1500], 20.00th=[ 1729],",
            "     | 30.00th=[ 1893], 40.00th=[ 2057], 50.00th=[ 2212], 60.00th=[ 2376],",
            "     | 70.00th=[ 2573], 80.00th=[ 2835], 90.00th=[ 3261], 95.00th=[ 3687],",
            f"     | 99.00th=[ {write_p99}], 99.50th=[ 5342], 99.90th=[ 6390], 99.95th=[ 6783],",
            "     | 99.99th=[ 7701]",
            "   bw (  KiB/s): min=164552, max=305752, per=100.00%, avg=263673.12, stdev=8873.53, samples=64",
            "   iops        : min=41137, max=76438, avg=65918.06, stdev=2218.41, samples=64",
            "  lat (usec)   : 50=0.01%, 250=0.04%, 500=0.15%, 750=0.30%, 1000=0.82%",
            "  lat (msec)   : 2=35.05%, 4=60.67%, 10=3.00%, 20=0.01%",
            "  cpu          : usr=4.19%, sys=9.77%, ctx=842822, majf=0, minf=0",
            "  IO depths    : 1=0.0%, 2=0.0%, 4=0.0%, 8=0.0%, 16=0.0%, 32=0.0%, >=64=100.0%",
            "     issued rwts: total=1225033,527258,0,0 short=0,0,0,0 dropped=0,0,0,0",
        ]
    lines += [
        "",
        "Run status group 0 (all jobs):",
        "   READ: bw=598MiB/s (627MB/s), 598MiB/s-598MiB/s (627MB/s-627MB/s), io=4787MiB (5019MB), run=8001-8001msec",
        "  WRITE: bw=257MiB/s (270MB/s), 257MiB/s-257MiB/s (270MB/s-270MB/s), io=2060MiB (2160MB), run=8001-8001msec",
        "",
    ]
    return "\n".join(lines) + "\n"


def build_runs(root: Path, *, reps: int = REPS, profiles: dict | None = None) -> dict:
    profiles = profiles or PROFILES
    for name, spec in profiles.items():
        runs = root / name
        runs.mkdir(parents=True, exist_ok=True)
        for rep in range(1, reps + 1):
            (runs / f"rep{rep}.log").write_text(
                report(
                    job=f"randrw_4k_{name}",
                    numjobs=spec["numjobs"],
                    iodepth=spec["iodepth"],
                ),
                encoding="utf-8",
            )
        (root / f"benchmark_fio_{name}_raw.log").write_text("raw\n", encoding="utf-8")
    return profiles


def run_parser(root: Path, output: Path, profiles: list[str], reps: int = REPS) -> subprocess.CompletedProcess:
    env = dict(os.environ)
    env.update(
        {
            "SOFTWARE_VERSION": "3.34",
            "EXPECTED_ARCH": "aarch64",
            "FIO_BLOCK_SIZE": "4k",
            "FIO_RW": "randrw",
            "FIO_RUNTIME": str(RUNTIME),
            "FIO_RAMP_TIME": "300",
            "FIO_RWMIXWRITE": "30",
            "FIO_RWMIXREAD": "70",
            "FIO_VM_ACCEL_USED": "kvm",
        }
    )
    return subprocess.run(
        [
            sys.executable,
            str(PARSER),
            "--runs-root",
            str(root),
            "--reps",
            str(reps),
            "--profiles",
            *profiles,
            "--output",
            str(output),
            "--raw-root",
            str(root),
        ],
        capture_output=True,
        text=True,
        env=env,
        check=False,
    )


def spec_args(profiles: dict) -> list[str]:
    return [f"{name}:{spec['numjobs']}:{spec['iodepth']}:{spec['luns']}" for name, spec in profiles.items()]


def test_parses_both_profiles_into_namespaced_metrics(tmp_path: Path) -> None:
    build_runs(tmp_path)
    output = tmp_path / "benchmark_fio.json"
    result = run_parser(tmp_path, output, spec_args(PROFILES))
    assert result.returncode == 0, result.stderr
    payload = json.loads(output.read_text(encoding="utf-8"))
    results = payload["results"]
    assert set(payload["samples"]["profiles"]) == {"qd1", "qd128"}
    for profile in PROFILES:
        for direction in ("read", "write"):
            for suffix in ("iops", "bw_mib", "clat_avg_us", "clat_p99_us"):
                assert f"fio.{profile}.{direction}.{suffix}" in results
        assert results[f"fio.{profile}.numjobs"]["value"] == PROFILES[profile]["numjobs"]
        assert results[f"fio.{profile}.iodepth"]["value"] == PROFILES[profile]["iodepth"]
    # the two profiles must never collapse into one key
    assert results["fio.qd1.read.iops"]["value"] == results["fio.qd128.read.iops"]["value"]
    assert len(results) == 12 * len(PROFILES)


def test_missing_repetition_fails(tmp_path: Path) -> None:
    build_runs(tmp_path)
    (tmp_path / "qd128" / f"rep{REPS}.log").unlink()
    output = tmp_path / "benchmark_fio.json"
    result = run_parser(tmp_path, output, spec_args(PROFILES))
    assert result.returncode == 2
    assert "missing" in result.stderr


def test_wrong_iodepth_fails(tmp_path: Path) -> None:
    build_runs(tmp_path)
    (tmp_path / "qd128" / "rep2.log").write_text(
        report(job="randrw_4k_qd128", numjobs=4, iodepth=8), encoding="utf-8"
    )
    result = run_parser(tmp_path, tmp_path / "out.json", spec_args(PROFILES))
    assert result.returncode == 2
    assert "iodepth" in result.stderr


def test_zero_throughput_fails(tmp_path: Path) -> None:
    build_runs(tmp_path)
    (tmp_path / "qd1" / "rep3.log").write_text(
        report(job="randrw_4k_qd1", numjobs=1, iodepth=1, read_iops="0"),
        encoding="utf-8",
    )
    result = run_parser(tmp_path, tmp_path / "out.json", spec_args(PROFILES))
    assert result.returncode == 2
    assert "positive" in result.stderr


def test_missing_write_report_fails(tmp_path: Path) -> None:
    build_runs(tmp_path)
    (tmp_path / "qd1" / "rep2.log").write_text(
        report(job="randrw_4k_qd1", numjobs=1, iodepth=1, drop_write=True),
        encoding="utf-8",
    )
    result = run_parser(tmp_path, tmp_path / "out.json", spec_args(PROFILES))
    assert result.returncode == 2
    assert "incomplete" in result.stderr


def test_profiles_are_required(tmp_path: Path) -> None:
    result = run_parser(tmp_path, tmp_path / "out.json", ["qd1:1:1"], reps=REPS)
    assert result.returncode != 0
    assert "bad profile spec" in result.stderr


if __name__ == "__main__":
    raise SystemExit(pytest.main([__file__, "-v"]))
