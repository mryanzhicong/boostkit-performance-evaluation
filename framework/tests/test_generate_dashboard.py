"""Unit tests for framework/generate_dashboard.py."""

from __future__ import annotations

import json
from datetime import datetime, timedelta, timezone
from pathlib import Path

import pytest

import generate_dashboard as gd


def _write_json(path: Path, payload: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(payload, ensure_ascii=False, indent=2), encoding="utf-8")


def _build_sample_repo(tmp_path: Path) -> tuple[Path, Path]:
    repo = tmp_path / "repo"
    (repo / "config").mkdir(parents=True)
    (repo / "config" / "categories.yaml").write_text(
        "categories:\n"
        "  AI:\n"
        "    - faiss\n"
        "    - tensorflow\n"
        "  Database:\n"
        "    - redis\n",
        encoding="utf-8",
    )
    (repo / "config" / "dashboard.yaml").write_text(
        "repository: example/perf-repo\n"
        "results_branch: performance-results\n"
        "aggregation: mean\n"
        "category_labels:\n"
        "  AI: AI / 搜推广\n"
        "  Database: 数据库\n"
        "core_software:\n"
        "  - faiss\n"
        "  - redis\n",
        encoding="utf-8",
    )
    for cat, sw, ver in (
        ("AI", "faiss", "1.14.3"),
        ("AI", "tensorflow", "2.20.0"),
        ("Database", "redis", "7.0.15"),
    ):
        case_dir = repo / "software" / cat / sw
        case_dir.mkdir(parents=True)
        (case_dir / "case.yaml").write_text(
            f"name: {sw}\ncategory: {cat}\nenabled: true\nversions:\n  - \"{ver}\"\n",
            encoding="utf-8",
        )

    results = tmp_path / "results"

    # faiss: older base run + newer base run + optimized run + baseline.json
    old_run = results / "AI" / "faiss" / "1.14.3" / "2026-10-01-10-00-00_100-1"
    _write_json(
        old_run / "manifest.json",
        {
            "category": "AI",
            "software": "faiss",
            "version": "1.14.3",
            "run_id": "100-1",
            "created_at": "2026-10-01T10:00:00+08:00",
            "workflow_url": "https://github.com/example/perf-repo/actions/runs/100",
            "architectures": ["aarch64", "x86_64"],
        },
    )
    _write_json(
        old_run / "comparison.json",
        {
            "metrics": {
                "qps": {"direction": "higher_is_better", "relative_performance": 0.90},
            }
        },
    )

    new_run = results / "AI" / "faiss" / "1.14.3" / "2026-11-08-12-00-00_200-1"
    _write_json(
        new_run / "manifest.json",
        {
            "category": "AI",
            "software": "faiss",
            "version": "1.14.3",
            "run_id": "200-1",
            "created_at": "2026-11-08T12:00:00+08:00",
            "workflow_url": "https://github.com/example/perf-repo/actions/runs/200",
            "architectures": ["aarch64", "x86_64"],
        },
    )
    _write_json(
        new_run / "comparison.json",
        {
            "metrics": {
                "qps": {"direction": "higher_is_better", "relative_performance": 1.20},
                "latency": {"direction": "lower_is_better", "relative_performance": 0.80},
                "info_only": {"direction": "neutral", "relative_performance": 9.99},
            }
        },
    )
    (new_run / "combined-report.md").write_text("# report\n", encoding="utf-8")

    opt_run = results / "AI" / "faiss" / "1.14.3" / "optimized" / "2026-11-10-12-00-00_201-1"
    _write_json(
        opt_run / "manifest.json",
        {
            "category": "AI",
            "software": "faiss",
            "version": "1.14.3",
            "variant": "optimized",
            "run_id": "201-1",
            "created_at": "2026-11-10T12:00:00+08:00",
            "workflow_url": "https://github.com/example/perf-repo/actions/runs/201",
            "architectures": ["aarch64", "x86_64"],
        },
    )
    _write_json(
        opt_run / "comparison.json",
        {
            "metrics": {
                "qps": {"direction": "higher_is_better", "relative_performance": 1.50},
                "latency": {"direction": "lower_is_better", "relative_performance": 1.00},
            }
        },
    )
    _write_json(
        results / "AI" / "faiss" / "1.14.3" / "baseline.json",
        {"run_id": "200-1", "updated_at": "2026-11-08T12:00:00+08:00"},
    )

    # tensorflow: aarch64-only run
    tf_run = results / "AI" / "tensorflow" / "2.20.0" / "2026-11-09-09-00-00_300-1"
    _write_json(
        tf_run / "manifest.json",
        {
            "category": "AI",
            "software": "tensorflow",
            "version": "2.20.0",
            "run_id": "300-1",
            "created_at": "2026-11-09T09:00:00+08:00",
            "workflow_url": "https://github.com/example/perf-repo/actions/runs/300",
            "architectures": ["aarch64"],
        },
    )

    # unregistered archive entry
    arch_run = results / "HPC" / "legacy_lib" / "1.0.0" / "2026-10-15-08-00-00_400-1"
    _write_json(
        arch_run / "manifest.json",
        {
            "category": "HPC",
            "software": "legacy_lib",
            "version": "1.0.0",
            "run_id": "400-1",
            "created_at": "2026-10-15T08:00:00+08:00",
            "architectures": ["aarch64", "x86_64"],
        },
    )
    _write_json(
        arch_run / "comparison.json",
        {"metrics": {"throughput": {"direction": "higher_is_better", "relative_performance": 1.1}}},
    )

    return repo, results


def test_compute_score_filters_neutral_and_supports_geomean() -> None:
    comparison = {
        "metrics": {
            "m1": {"direction": "higher_is_better", "relative_performance": 1.0},
            "m2": {"direction": "lower_is_better", "relative_performance": 4.0},
            "m3": {"direction": "neutral", "relative_performance": 100.0},
            "m4": {"direction": "higher_is_better", "relative_performance": None},
        }
    }
    mean_score, count, ge1 = gd.compute_score(comparison, aggregation="mean")
    assert mean_score == pytest.approx(2.5)
    assert count == 2
    assert ge1 == 2

    geo_score, count, _ = gd.compute_score(comparison, aggregation="geomean")
    assert geo_score == pytest.approx(2.0)
    assert count == 2

    filtered_score, fcount, _ = gd.compute_score(
        comparison, aggregation="mean", metric_filters=["^m1$"]
    )
    assert filtered_score == pytest.approx(1.0)
    assert fcount == 1


def test_collect_and_render_dashboard(tmp_path: Path) -> None:
    repo, results = _build_sample_repo(tmp_path)
    registered, archive, cat_order, cfg = gd.collect_dashboard_rows(
        repo, results_ref=None, results_dir=results
    )

    assert cat_order == ["AI", "Database"]
    assert len(registered) == 3
    assert len(archive) == 1

    by_sw = {row.software: row for row in registered}
    assert by_sw["faiss"].base_score == pytest.approx(1.0)
    assert by_sw["faiss"].optimized_score == pytest.approx(1.25)
    assert by_sw["faiss"].baselineized is True
    assert by_sw["faiss"].status_text == "✅&nbsp;已出基线"
    assert by_sw["tensorflow"].status_text == "🟡&nbsp;仅&nbsp;aarch64"
    assert by_sw["redis"].status_text == "⚪&nbsp;暂无"

    fixed_time = datetime(2026, 11, 30, 15, 0, 0, tzinfo=timezone(timedelta(hours=8)))
    md = gd.render_markdown(
        registered,
        archive,
        cat_order,
        cfg,
        report_link_mode="github",
        generated_at=fixed_time,
    )
    assert "# 开源组件开箱优化性能看板" in md
    assert "### `AI` · AI / 搜推广" in md
    assert "⭐&nbsp;**faiss**" in md
    assert "🟢&nbsp;**1.0000**" in md
    assert "🟢&nbsp;**1.2500**&nbsp;(+25.0%)" in md
    assert "https://github.com/example/perf-repo/blob/performance-results/AI/faiss/1.14.3/2026-11-08-12-00-00_200-1/combined-report.md" in md
    assert "🟡&nbsp;仅&nbsp;aarch64" in md
    assert "⚪&nbsp;暂无" in md
    assert "legacy_lib" in md

    md_rel = gd.render_markdown(
        registered,
        archive,
        cat_order,
        cfg,
        report_link_mode="relative",
        generated_at=fixed_time,
    )
    assert "(AI/faiss/1.14.3/2026-11-08-12-00-00_200-1/combined-report.md)" in md_rel

    payload = gd.build_json_payload(registered, archive, cfg, generated_at=fixed_time)
    assert payload["summary"]["total_registered"] == 3
    assert payload["summary"]["adapted_count"] == 1
    assert payload["summary"]["optimized_count"] == 1
    assert payload["summary"]["baselineized_count"] == 1
    assert payload["summary"]["archive_count"] == 1

    history_md = gd.render_software_history_markdown(
        by_sw["faiss"],
        cfg,
        report_link_mode="github",
        generated_at=fixed_time,
    )
    assert "# faiss `1.14.3` 历史性能趋势" in history_md
    assert "xychart-beta" in history_md
    assert "+11.1%" in history_md  # 1.0 / 0.9 - 1
    assert "<code>qps</code>" in history_md
    assert "info_only" not in history_md

    readme_file = tmp_path / "README.md"
    readme_file.write_text(
        "# Title\n\n<!-- DASHBOARD:START -->\nold\n<!-- DASHBOARD:END -->\n\nFooter\n",
        encoding="utf-8",
    )
    summary_md = gd.render_readme_summary_markdown(
        registered, cat_order, cfg, generated_at=fixed_time
    )
    gd.update_readme_summary(readme_file, summary_md)
    updated_readme = readme_file.read_text(encoding="utf-8")
    assert "## 性能总览（`aarch64 vs x86_64`）" in updated_readme
    assert "| **Total** | **总计** | **3** | **2** | **1** | **1** | **1** |" in updated_readme
    assert "Footer" in updated_readme
    assert "old" not in updated_readme


def test_resolve_repository_priority(monkeypatch: pytest.MonkeyPatch, tmp_path: Path) -> None:
    cfg = {"repository": "cfg-org/cfg-repo"}

    monkeypatch.setenv("GITHUB_REPOSITORY", "env-org/env-repo")
    assert gd.resolve_repository(tmp_path, cfg, cli_repository="cli-org/cli-repo") == "cli-org/cli-repo"
    assert gd.resolve_repository(tmp_path, cfg) == "env-org/env-repo"

    monkeypatch.delenv("GITHUB_REPOSITORY", raising=False)
    assert gd.resolve_repository(tmp_path, cfg) == "cfg-org/cfg-repo"
    assert gd.resolve_repository(tmp_path, {}) == ""
