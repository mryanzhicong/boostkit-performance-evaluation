"""Tests for framework.render_readme_results (README 实测结果 generation)."""

from __future__ import annotations

import json
from pathlib import Path

import pytest

from render_readme_results import (
    SECTION_BEGIN,
    SECTION_END,
    collect_results,
    render_section,
    update_readme,
)


def _normalized(architecture: str, run_id: str) -> dict:
    return {
        "category": "Bigdata",
        "software": "demo",
        "version": "1.0.0",
        "architecture": architecture,
        "run_id": run_id,
        "status": "passed",
        "cleanup_status": "passed",
        "build_info": {
            "requested_version": "1.0.0",
            "actual_version": "1.0.0",
            "recorded_at": "2026-12-26T06:00:00Z",
            "architecture": architecture,
            "run_id": run_id,
        },
        "parameters": {"build_variant": {"variant": "base"}},
        "system_info": {
            "cpu_model": "Kunpeng 950",
            "cpu_count": 384,
            "platform": "openEuler 24.03",
            "kernel": "6.6.0",
            "numa": "available: 4 nodes (0-3)\nnode 0 size: 192604 MB",
        },
        "test_tools": {"demo-bench": {"version": "2.0"}},
        "metrics": {
            "demo.throughput": {
                "value": 123.5, "unit": "ops/s", "direction": "higher_is_better", "group": "core",
            },
            "demo.suite.elapsed": {
                "value": 10, "unit": "s", "direction": "lower_is_better", "group": "suite",
            },
            "demo.case.query1": {
                "value": 1.5, "unit": "s", "direction": "lower_is_better", "group": "query1",
            },
            "demo.case.query2": {
                "value": 2.5, "unit": "s", "direction": "lower_is_better", "group": "query2",
            },
        },
    }


def _write_result(tmp_path: Path, architecture: str) -> Path:
    run_dir = tmp_path / "2026-12-26-14-00-00_1234-1" / architecture
    run_dir.mkdir(parents=True)
    path = run_dir / "normalized_result.json"
    path.write_text(
        json.dumps(_normalized(architecture, "1234-1"), ensure_ascii=False), encoding="utf-8"
    )
    return path


def test_render_section_lists_every_metric_and_provenance(tmp_path: Path) -> None:
    result_path = _write_result(tmp_path, "x86_64")
    results = collect_results([result_path])
    section = render_section(results, "example/boostkit-performance-evaluation")
    assert SECTION_BEGIN in section and SECTION_END in section
    assert "## 实测结果" in section
    # every metric appears with value, unit and direction
    for name, metric in _normalized("x86_64", "1234-1")["metrics"].items():
        assert name in section
        assert str(metric["value"]) in section
    assert "指标总数：4 项" in section
    # single-metric groups collapse into one table that keeps the group label
    assert "#### 分组单项指标" in section
    assert "| query2 |" in section
    # provenance carries run id, workflow URL and workflow status
    assert "`1234-1`" in section
    assert "https://github.com/example/boostkit-performance-evaluation/actions/runs/1234" in section
    assert "status=`passed`" in section


def test_update_readme_appends_once_then_replaces(tmp_path: Path) -> None:
    readme = tmp_path / "README.md"
    readme.write_text("# Demo\n\n## 已知限制\n\n- 旧的说明。\n", encoding="utf-8")
    result_path = _write_result(tmp_path, "x86_64")
    section = render_section(collect_results([result_path]), None)
    assert update_readme(readme, section) == "appended section"
    first = readme.read_text(encoding="utf-8")
    assert first.startswith("# Demo")
    assert first.count("## 实测结果") == 1
    # regenerating is idempotent and does not duplicate content
    assert update_readme(readme, section) == "replaced generated section"
    second = readme.read_text(encoding="utf-8")
    assert second.count("## 实测结果") == 1
    assert second.count(SECTION_BEGIN) == 1
    assert second.rstrip().endswith(SECTION_END)


def test_update_readme_replaces_existing_measured_heading(tmp_path: Path) -> None:
    readme = tmp_path / "README.md"
    readme.write_text("# Demo\n\n## 实测结果\n\n（待回填）\n", encoding="utf-8")
    result_path = _write_result(tmp_path, "aarch64")
    section = render_section(collect_results([result_path]), None)
    assert "skipped" in update_readme(readme, section)
    assert "（待回填）" in readme.read_text(encoding="utf-8")
    assert update_readme(readme, section, replace_existing=True) == "replaced existing heading section"
    updated = readme.read_text(encoding="utf-8")
    assert "（待回填）" not in updated
    assert "（待回填）" not in updated and "### aarch64" in updated


def test_update_readme_rewrites_no_number_bullet(tmp_path: Path) -> None:
    readme = tmp_path / "README.md"
    readme.write_text(
        "# Demo\n\n## 已知限制\n\n- **无基准数字**：本 README 不写任何未经产物验证的数值。\n",
        encoding="utf-8",
    )
    result_path = _write_result(tmp_path, "x86_64")
    section = render_section(collect_results([result_path]), None)
    update_readme(readme, section)
    text = readme.read_text(encoding="utf-8")
    assert "无基准数字" not in text
    assert "实测数字" in text


def test_render_result_rejects_missing_metrics(tmp_path: Path) -> None:
    run_dir = tmp_path / "2026-12-26-14-00-00_1234-1" / "x86_64"
    run_dir.mkdir(parents=True)
    path = run_dir / "normalized_result.json"
    payload = _normalized("x86_64", "1234-1")
    payload["metrics"] = {}
    path.write_text(json.dumps(payload), encoding="utf-8")
    with pytest.raises(ValueError):
        render_section(collect_results([path]), None)
