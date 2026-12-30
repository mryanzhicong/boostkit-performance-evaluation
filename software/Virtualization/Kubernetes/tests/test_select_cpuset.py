#!/usr/bin/env python3
"""Tests for the x86_64 cpuset fallback used by the UnixBench container cases."""

from __future__ import annotations

import importlib.util
from pathlib import Path

import pytest

SCRIPT = Path(__file__).resolve().parents[1] / "scripts" / "results" / "select_cpuset.py"
SPEC = importlib.util.spec_from_file_location("select_cpuset", SCRIPT)
assert SPEC is not None and SPEC.loader is not None
select_cpuset = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(select_cpuset)


def test_skips_cpu_zero_and_returns_32_cpus() -> None:
    chosen = select_cpuset.select_cpuset(list(range(64)))
    assert chosen == list(range(1, 33))


def test_uses_all_cpus_when_zero_is_not_present() -> None:
    chosen = select_cpuset.select_cpuset(list(range(1, 65)))
    assert chosen == list(range(1, 33))


def test_requires_32_online_cpus() -> None:
    with pytest.raises(SystemExit):
        select_cpuset.select_cpuset(list(range(16)))


def test_formats_without_spaces() -> None:
    assert select_cpuset.format_cpuset([1, 2, 3]) == "1,2,3"
