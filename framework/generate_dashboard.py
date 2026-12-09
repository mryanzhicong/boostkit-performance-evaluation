#!/usr/bin/env python3
"""Generate a repository-native Markdown performance overview dashboard."""

from __future__ import annotations

import argparse
import json
import math
import os
import re
import subprocess
from dataclasses import dataclass, field
from datetime import datetime, timedelta, timezone
from pathlib import Path
from typing import Any
from urllib.parse import quote

import catalog

ROOT = Path(__file__).resolve().parents[1]
RESULT_TIMEZONE = timezone(timedelta(hours=8))
DEFAULT_RESULTS_BRANCH = "performance-results"
RUN_DIR_PATTERN = re.compile(r"^\d{4}-\d{2}-\d{2}-\d{2}-\d{2}-\d{2}_.+$")
GITHUB_REMOTE_PATTERN = re.compile(
    r"(?:github\.com[:/])([A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+?)(?:\.git)?/?$"
)


@dataclass
class RunRecord:
    category: str
    software: str
    version: str
    variant: str  # "base" or "optimized"
    run_dir: str
    rel_path: str
    created_at: str = ""
    run_id: str = ""
    workflow_url: str = ""
    architectures: list[str] = field(default_factory=list)
    has_report: bool = False
    score: float | None = None
    metric_count: int = 0
    ge1_metric_count: int = 0
    metrics_snapshot: dict[str, dict[str, Any]] = field(default_factory=dict)


@dataclass
class DashboardRow:
    category: str
    category_label: str
    software: str
    version: str
    core: bool
    registered: bool
    benchmark: str = ""
    baselineized: bool = False
    baseline_updated_at: str = ""
    base_run: RunRecord | None = None
    optimized_run: RunRecord | None = None
    latest_manifest_run: RunRecord | None = None
    history_count: int = 0
    base_history: list[RunRecord] = field(default_factory=list)
    optimized_history: list[RunRecord] = field(default_factory=list)
    all_runs: list[RunRecord] = field(default_factory=list)

    @property
    def base_score(self) -> float | None:
        return self.base_run.score if self.base_run is not None else None

    @property
    def prev_base_score(self) -> float | None:
        if len(self.base_history) < 2:
            return None
        return self.base_history[-2].score

    @property
    def optimized_score(self) -> float | None:
        return self.optimized_run.score if self.optimized_run is not None else None

    @property
    def has_baseline(self) -> bool:
        return self.base_score is not None

    @property
    def status_text(self) -> str:
        if self.has_baseline:
            return "✅&nbsp;已出基线"
        if self.latest_manifest_run is not None:
            arches = sorted(set(self.latest_manifest_run.architectures))
            if arches == ["aarch64"]:
                return "🟡&nbsp;仅&nbsp;aarch64"
            if arches == ["x86_64"]:
                return "🟡&nbsp;仅&nbsp;x86_64"
            if len(arches) >= 2:
                return "🟡&nbsp;待对比"
            return "🟡&nbsp;单次记录"
        return "⚪&nbsp;暂无"


def load_dashboard_config(root: Path = ROOT, config_path: Path | None = None) -> dict[str, Any]:
    path = config_path or (root / "config" / "dashboard.yaml")
    if not path.is_file():
        return {}
    data = catalog.load_yaml(path)
    return data if isinstance(data, dict) else {}


def detect_git_origin_repository(root: Path = ROOT) -> str:
    try:
        proc = subprocess.run(
            ["git", "-C", str(root), "remote", "get-url", "origin"],
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
            check=True,
        )
    except (OSError, subprocess.CalledProcessError):
        return ""
    url = proc.stdout.strip()
    match = GITHUB_REMOTE_PATTERN.search(url)
    return match.group(1) if match else ""


def resolve_repository(
    root: Path = ROOT,
    cfg: dict[str, Any] | None = None,
    *,
    cli_repository: str | None = None,
) -> str:
    if cli_repository and cli_repository.strip():
        return cli_repository.strip()
    env_repo = os.environ.get("GITHUB_REPOSITORY", "").strip()
    if env_repo:
        return env_repo
    cfg_repo = str((cfg or {}).get("repository") or "").strip()
    if cfg_repo:
        return cfg_repo
    return detect_git_origin_repository(root)


def _detect_benchmark_name(case_data: dict[str, Any]) -> str:
    test_tools = case_data.get("test_tools")
    if isinstance(test_tools, dict) and test_tools:
        software_name = str(case_data.get("name", "")).lower()
        non_self = [
            str(tool)
            for tool in test_tools
            if str(tool).lower() != software_name
        ]
        selected = non_self if non_self else [str(tool) for tool in test_tools]
        return ", ".join(selected[:2])
    return ""


def load_registered_entries(
    root: Path = ROOT,
    dashboard_cfg: dict[str, Any] | None = None,
) -> tuple[list[dict[str, Any]], list[str]]:
    cfg = dashboard_cfg or {}
    core_set = {str(name).lower() for name in cfg.get("core_software", [])}
    category_labels = cfg.get("category_labels", {}) or {}
    registry = catalog.configured_software(root)
    entries: list[dict[str, Any]] = []
    category_order = list(registry.keys())

    for category, software_names in registry.items():
        label = str(category_labels.get(category, category))
        for software in software_names:
            case_path = root / "software" / category / software / "case.yaml"
            versions: list[str] = ["—"]
            benchmark = ""
            enabled = True
            if case_path.is_file():
                case_data = catalog.load_yaml(case_path)
                raw_versions = case_data.get("versions")
                if isinstance(raw_versions, list) and raw_versions:
                    versions = [str(v) for v in raw_versions]
                benchmark = _detect_benchmark_name(case_data)
                enabled = bool(case_data.get("enabled", True))
            if not enabled:
                continue
            for version in versions:
                entries.append(
                    {
                        "category": category,
                        "category_label": label,
                        "software": software,
                        "version": version,
                        "core": software.lower() in core_set,
                        "benchmark": benchmark,
                    }
                )
    return entries, category_order


def compute_score(
    comparison: dict[str, Any],
    *,
    aggregation: str = "mean",
    metric_filters: list[str] | None = None,
) -> tuple[float | None, int, int]:
    metrics = comparison.get("metrics")
    if not isinstance(metrics, dict):
        return None, 0, 0

    patterns = [re.compile(pattern) for pattern in (metric_filters or [])]
    values: list[float] = []
    for name, item in metrics.items():
        if not isinstance(item, dict):
            continue
        if item.get("direction") == "neutral":
            continue
        rel = item.get("relative_performance")
        if rel is None or isinstance(rel, bool):
            continue
        try:
            ratio = float(rel)
        except (TypeError, ValueError):
            continue
        if not math.isfinite(ratio) or ratio <= 0:
            continue
        if patterns and not any(p.search(str(name)) for p in patterns):
            continue
        values.append(ratio)

    if not values:
        return None, 0, 0

    if aggregation == "geomean":
        score = math.exp(sum(math.log(v) for v in values) / len(values))
    else:
        score = sum(values) / len(values)
    ge1_count = sum(1 for v in values if v >= 1.0)
    return score, len(values), ge1_count


def _parse_result_path(rel_path: str) -> tuple[str, str, str, str, str, str] | None:
    """Parse a relative path inside performance-results.

    Returns (category, software, version, variant, run_dir, leaf_filename)
    for top-level files inside a run directory, or
    (category, software, version, "base", "", "baseline.json") for baseline.json.
    """
    parts = Path(rel_path).parts
    if len(parts) == 4 and parts[3] == "baseline.json":
        return parts[0], parts[1], parts[2], "base", "", "baseline.json"
    if len(parts) == 5 and parts[4] in {"manifest.json", "comparison.json", "combined-report.md"}:
        if RUN_DIR_PATTERN.match(parts[3]):
            return parts[0], parts[1], parts[2], "base", parts[3], parts[4]
    if (
        len(parts) == 6
        and parts[3] == "optimized"
        and parts[5] in {"manifest.json", "comparison.json", "combined-report.md"}
    ):
        if RUN_DIR_PATTERN.match(parts[4]):
            return parts[0], parts[1], parts[2], "optimized", parts[4], parts[5]
    return None


def _read_git_blobs(repo_root: Path, ref: str, paths: list[str]) -> dict[str, bytes]:
    if not paths:
        return {}
    stdin_payload = "".join(f"{ref}:{path}\n" for path in paths).encode("utf-8")
    proc = subprocess.run(
        ["git", "-C", str(repo_root), "cat-file", "--batch"],
        input=stdin_payload,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        check=True,
    )
    out = proc.stdout
    blobs: dict[str, bytes] = {}
    offset = 0
    for path in paths:
        newline = out.find(b"\n", offset)
        if newline == -1:
            break
        header = out[offset:newline].decode("utf-8", errors="replace").strip()
        offset = newline + 1
        if header.endswith(" missing"):
            continue
        header_parts = header.split()
        if len(header_parts) < 3:
            continue
        size = int(header_parts[2])
        content = out[offset : offset + size]
        offset += size + 1  # trailing newline after blob
        blobs[path] = content
    return blobs


def load_results_from_git(
    repo_root: Path,
    ref: str,
) -> tuple[dict[str, dict[str, Any]], set[str]]:
    proc = subprocess.run(
        [
            "git",
            "-C",
            str(repo_root),
            "-c",
            "core.quotepath=false",
            "ls-tree",
            "-r",
            "--name-only",
            ref,
        ],
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True,
        check=True,
    )
    json_paths: list[str] = []
    report_paths: set[str] = set()
    for line in proc.stdout.splitlines():
        parsed = _parse_result_path(line)
        if parsed is None:
            continue
        leaf = parsed[5]
        if leaf == "combined-report.md":
            report_paths.add(line)
        else:
            json_paths.append(line)

    blobs = _read_git_blobs(repo_root, ref, json_paths)
    parsed_jsons: dict[str, dict[str, Any]] = {}
    for path, raw in blobs.items():
        try:
            data = json.loads(raw.decode("utf-8"))
        except (UnicodeDecodeError, json.JSONDecodeError):
            continue
        if isinstance(data, dict):
            parsed_jsons[path] = data
    return parsed_jsons, report_paths


def load_results_from_dir(
    results_dir: Path,
) -> tuple[dict[str, dict[str, Any]], set[str]]:
    parsed_jsons: dict[str, dict[str, Any]] = {}
    report_paths: set[str] = set()
    if not results_dir.is_dir():
        return parsed_jsons, report_paths

    for path in results_dir.rglob("*"):
        if not path.is_file():
            continue
        rel = path.relative_to(results_dir).as_posix()
        parsed = _parse_result_path(rel)
        if parsed is None:
            continue
        if parsed[5] == "combined-report.md":
            report_paths.add(rel)
            continue
        try:
            data = json.loads(path.read_text(encoding="utf-8"))
        except (OSError, UnicodeDecodeError, json.JSONDecodeError):
            continue
        if isinstance(data, dict):
            parsed_jsons[rel] = data
    return parsed_jsons, report_paths


def _sort_key_run(run: RunRecord) -> tuple[str, str]:
    return (run.created_at or "", run.run_dir)


def collect_dashboard_rows(
    root: Path = ROOT,
    *,
    results_ref: str | None = DEFAULT_RESULTS_BRANCH,
    results_dir: Path | None = None,
    config_path: Path | None = None,
    cli_repository: str | None = None,
) -> tuple[list[DashboardRow], list[DashboardRow], list[str], dict[str, Any]]:
    cfg = load_dashboard_config(root, config_path)
    cfg = dict(cfg)
    cfg["repository"] = resolve_repository(root, cfg, cli_repository=cli_repository)
    aggregation = str(cfg.get("aggregation", "mean"))
    if aggregation not in {"mean", "geomean"}:
        aggregation = "mean"
    metric_filters_map = cfg.get("metric_filters", {}) or {}
    category_labels = cfg.get("category_labels", {}) or {}
    core_set = {str(name).lower() for name in cfg.get("core_software", [])}

    registered_entries, category_order = load_registered_entries(root, cfg)

    if results_dir is not None:
        json_files, report_paths = load_results_from_dir(results_dir)
    elif results_ref:
        json_files, report_paths = load_results_from_git(root, results_ref)
    else:
        json_files, report_paths = {}, set()

    # Group runs by (category, software, version, variant, run_dir)
    runs_by_key: dict[tuple[str, str, str, str, str], RunRecord] = {}
    baselines: dict[tuple[str, str, str], dict[str, Any]] = {}

    for rel_path, payload in json_files.items():
        parsed = _parse_result_path(rel_path)
        if parsed is None:
            continue
        category, software, version, variant, run_dir, leaf = parsed
        if leaf == "baseline.json":
            baselines[(category, software, version)] = payload
            continue

        run_rel_dir = (
            f"{category}/{software}/{version}/optimized/{run_dir}"
            if variant == "optimized"
            else f"{category}/{software}/{version}/{run_dir}"
        )
        key = (category, software, version, variant, run_dir)
        record = runs_by_key.get(key)
        if record is None:
            record = RunRecord(
                category=category,
                software=software,
                version=version,
                variant=variant,
                run_dir=run_dir,
                rel_path=run_rel_dir,
                has_report=f"{run_rel_dir}/combined-report.md" in report_paths,
            )
            runs_by_key[key] = record

        if leaf == "manifest.json":
            record.created_at = str(payload.get("created_at") or record.created_at)
            record.run_id = str(payload.get("run_id") or record.run_id)
            record.workflow_url = str(payload.get("workflow_url") or record.workflow_url)
            arches = payload.get("architectures")
            if isinstance(arches, list):
                record.architectures = [str(a) for a in arches]
        elif leaf == "comparison.json":
            filters = metric_filters_map.get(software)
            if isinstance(filters, str):
                filters = [filters]
            score, metric_count, ge1_count = compute_score(
                payload,
                aggregation=aggregation,
                metric_filters=filters if isinstance(filters, list) else None,
            )
            record.score = score
            record.metric_count = metric_count
            record.ge1_metric_count = ge1_count
            raw_metrics = payload.get("metrics")
            if isinstance(raw_metrics, dict):
                snapshot: dict[str, dict[str, Any]] = {}
                for m_name, m_item in raw_metrics.items():
                    if not isinstance(m_item, dict) or m_item.get("direction") == "neutral":
                        continue
                    rel = m_item.get("relative_performance")
                    if rel is None or isinstance(rel, bool):
                        continue
                    snapshot[str(m_name)] = {
                        "x86_64": m_item.get("x86_64"),
                        "aarch64": m_item.get("aarch64"),
                        "unit": m_item.get("unit", ""),
                        "direction": m_item.get("direction", ""),
                        "group": m_item.get("group", ""),
                        "relative_performance": rel,
                    }
                record.metrics_snapshot = snapshot

    # Group runs by (software_lower, version) so category renames still match cleanly,
    # while preferring exact (category, software, version) matches first.
    runs_by_exact: dict[tuple[str, str, str], list[RunRecord]] = {}
    runs_by_sw_ver: dict[tuple[str, str], list[RunRecord]] = {}
    for rec in runs_by_key.values():
        runs_by_exact.setdefault((rec.category, rec.software.lower(), rec.version), []).append(rec)
        runs_by_sw_ver.setdefault((rec.software.lower(), rec.version), []).append(rec)

    matched_keys: set[tuple[str, str, str]] = set()
    registered_rows: list[DashboardRow] = []

    for entry in registered_entries:
        cat = entry["category"]
        sw = entry["software"]
        ver = entry["version"]
        exact_key = (cat, sw.lower(), ver)
        runs = runs_by_exact.get(exact_key)
        if runs:
            matched_keys.add(exact_key)
        else:
            runs = runs_by_sw_ver.get((sw.lower(), ver), [])
            for rec in runs:
                matched_keys.add((rec.category, rec.software.lower(), rec.version))

        base_scored = sorted(
            (r for r in runs if r.variant == "base" and r.score is not None),
            key=_sort_key_run,
        )
        opt_scored = sorted(
            (r for r in runs if r.variant == "optimized" and r.score is not None),
            key=_sort_key_run,
        )
        all_sorted = sorted(runs, key=_sort_key_run)
        base_run = base_scored[-1] if base_scored else None
        opt_run = opt_scored[-1] if opt_scored else None
        latest_manifest = all_sorted[-1] if all_sorted else None

        baseline_obj = baselines.get((cat, sw, ver))
        registered_rows.append(
            DashboardRow(
                category=cat,
                category_label=entry["category_label"],
                software=sw,
                version=ver,
                core=entry["core"],
                registered=True,
                benchmark=entry["benchmark"],
                baselineized=baseline_obj is not None,
                baseline_updated_at=str((baseline_obj or {}).get("updated_at", "")),
                base_run=base_run,
                optimized_run=opt_run,
                latest_manifest_run=latest_manifest,
                history_count=len(runs),
                base_history=base_scored,
                optimized_history=opt_scored,
                all_runs=all_sorted,
            )
        )

    # Collect unregistered historical-only (category, software, version) groups
    archive_rows: list[DashboardRow] = []
    for (cat, sw_lower, ver), runs in sorted(runs_by_exact.items()):
        if (cat, sw_lower, ver) in matched_keys:
            continue
        sample = runs[0]
        base_scored = sorted(
            (r for r in runs if r.variant == "base" and r.score is not None),
            key=_sort_key_run,
        )
        opt_scored = sorted(
            (r for r in runs if r.variant == "optimized" and r.score is not None),
            key=_sort_key_run,
        )
        all_sorted = sorted(runs, key=_sort_key_run)
        base_run = base_scored[-1] if base_scored else None
        opt_run = opt_scored[-1] if opt_scored else None
        latest_manifest = all_sorted[-1] if all_sorted else None
        baseline_obj = baselines.get((cat, sample.software, ver))
        archive_rows.append(
            DashboardRow(
                category=cat,
                category_label=str(category_labels.get(cat, cat)),
                software=sample.software,
                version=ver,
                core=sw_lower in core_set,
                registered=False,
                baselineized=baseline_obj is not None,
                baseline_updated_at=str((baseline_obj or {}).get("updated_at", "")),
                base_run=base_run,
                optimized_run=opt_run,
                latest_manifest_run=latest_manifest,
                history_count=len(runs),
                base_history=base_scored,
                optimized_history=opt_scored,
                all_runs=all_sorted,
            )
        )

    return registered_rows, archive_rows, category_order, cfg


def _fmt_score(score: float | None) -> str:
    if score is None:
        return "—"
    if score >= 1.0:
        icon = "🟢"
    elif score >= 0.85:
        icon = "🟠"
    else:
        icon = "🔴"
    return f"{icon}&nbsp;**{score:.4f}**"


def _fmt_opt_cell(base_score: float | None, opt_score: float | None) -> str:
    if opt_score is None:
        return "—"
    score_str = _fmt_score(opt_score)
    gain = _fmt_gain(base_score, opt_score)
    return f"{score_str}&nbsp;({gain})" if gain != "—" else score_str


def _fmt_gain(base_score: float | None, opt_score: float | None) -> str:
    if base_score is None or opt_score is None or base_score <= 0:
        return "—"
    delta = (opt_score / base_score - 1.0) * 100.0
    sign = "+" if delta >= 0 else ""
    return f"{sign}{delta:.1f}%"


def _fmt_date(iso_text: str) -> str:
    if not iso_text:
        return "—"
    return iso_text[:10].replace("-", "&#8209;")


def _build_report_link(
    run: RunRecord | None,
    *,
    report_link_mode: str,
    repository: str,
    results_branch: str,
) -> str:
    if run is None:
        return "—"
    parts: list[str] = []
    if run.has_report:
        encoded = quote(f"{run.rel_path}/combined-report.md", safe="/")
        if report_link_mode == "relative" or not repository:
            url = encoded
        else:
            url = f"https://github.com/{repository}/blob/{results_branch}/{encoded}"
        parts.append(f"[报告]({url})")
    if run.workflow_url:
        parts.append(f"[CI]({run.workflow_url})")
    return "&nbsp;·&nbsp;".join(parts) if parts else "—"


def _pct(numerator: int, denominator: int) -> str:
    if denominator <= 0:
        return "0.0%"
    return f"{(numerator / denominator) * 100.0:.1f}%"


README_START_MARKER = "<!-- DASHBOARD:START -->"
README_END_MARKER = "<!-- DASHBOARD:END -->"


def _render_category_summary_table(
    registered_rows: list[DashboardRow],
    category_order: list[str],
) -> list[str]:
    total = len(registered_rows)
    core_total = sum(1 for r in registered_rows if r.core)
    adapted_rows = [r for r in registered_rows if r.has_baseline]
    adapted_count = len(adapted_rows)
    ge1_count = sum(1 for r in adapted_rows if (r.base_score or 0.0) >= 1.0)
    opt_rows = [r for r in registered_rows if r.optimized_score is not None]

    lines = [
        "| 领域（英文） | 领域（中文） | 已注册 | 核心数 | 已出 Base 基线 | Base ≥ 1.0 | Optimized | Base 均分 |",
        "| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: |",
    ]
    for cat in category_order:
        cat_rows = [r for r in registered_rows if r.category == cat]
        if not cat_rows:
            continue
        label = cat_rows[0].category_label
        cat_core = sum(1 for r in cat_rows if r.core)
        cat_base = [r for r in cat_rows if r.has_baseline]
        cat_ge1 = sum(1 for r in cat_base if (r.base_score or 0.0) >= 1.0)
        cat_opt = sum(1 for r in cat_rows if r.optimized_score is not None)
        avg_score = (
            f"{sum(r.base_score for r in cat_base if r.base_score is not None) / len(cat_base):.4f}"
            if cat_base
            else "—"
        )
        lines.append(
            f"| `{cat}` | {label} | {len(cat_rows)} | {cat_core} | {len(cat_base)} | {cat_ge1} | {cat_opt} | {avg_score} |"
        )

    overall_avg = (
        f"**{sum(r.base_score for r in adapted_rows if r.base_score is not None) / len(adapted_rows):.4f}**"
        if adapted_rows
        else "—"
    )
    lines.append(
        f"| **Total** | **总计** | **{total}** | **{core_total}** | **{adapted_count}** | **{ge1_count}** | **{len(opt_rows)}** | {overall_avg} |"
    )
    return lines


def render_readme_summary_markdown(
    registered_rows: list[DashboardRow],
    category_order: list[str],
    cfg: dict[str, Any],
    *,
    dashboard_link: str = "DASHBOARD.md",
    generated_at: datetime | None = None,
) -> str:
    now = generated_at or datetime.now(RESULT_TIMEZONE)
    now_str = now.astimezone(RESULT_TIMEZONE).strftime("%Y-%m-%d %H:%M:%S UTC+8")
    total = len(registered_rows)
    adapted_count = sum(1 for r in registered_rows if r.has_baseline)
    ge1_count = sum(1 for r in registered_rows if r.has_baseline and (r.base_score or 0.0) >= 1.0)
    lines = [
        "## 性能总览（`aarch64 vs x86_64`）",
        "",
        f"> 更新时间：`{now_str}` ｜ 已出 Base 基线：**{adapted_count} / {total}**（{_pct(adapted_count, total)}）｜ Base ≥ 1.0：**{ge1_count} / {adapted_count}**（{_pct(ge1_count, adapted_count)}）",
        "",
        *_render_category_summary_table(registered_rows, category_order),
        "",
        f"👉 **[查看完整 {total} 款组件清单与历史趋势 → {dashboard_link}]({dashboard_link})**（本地刷新：`python3 framework/generate_dashboard.py --history-dir doc/dashboard --readme README.md`）",
    ]
    return "\n".join(lines)


def update_readme_summary(readme_path: Path, summary_block: str) -> None:
    content = readme_path.read_text(encoding="utf-8")
    start_idx = content.find(README_START_MARKER)
    end_idx = content.find(README_END_MARKER)
    if start_idx == -1 or end_idx == -1 or end_idx < start_idx:
        raise ValueError(
            f"{readme_path} must contain {README_START_MARKER} and {README_END_MARKER} markers"
        )
    replacement = f"{README_START_MARKER}\n{summary_block}\n{README_END_MARKER}"
    new_content = content[:start_idx] + replacement + content[end_idx + len(README_END_MARKER) :]
    readme_path.write_text(new_content, encoding="utf-8")


def render_markdown(
    registered_rows: list[DashboardRow],
    archive_rows: list[DashboardRow],
    category_order: list[str],
    cfg: dict[str, Any],
    *,
    report_link_mode: str = "github",
    history_links: dict[tuple[str, str, str], str] | None = None,
    generated_at: datetime | None = None,
) -> str:
    now = generated_at or datetime.now(RESULT_TIMEZONE)
    now_str = now.astimezone(RESULT_TIMEZONE).strftime("%Y-%m-%d %H:%M:%S UTC+8")
    repository = str(cfg.get("repository") or "")
    results_branch = str(cfg.get("results_branch", DEFAULT_RESULTS_BRANCH))
    aggregation = str(cfg.get("aggregation", "mean"))
    agg_label = "几何平均值" if aggregation == "geomean" else "算术平均值"

    total = len(registered_rows)
    core_total = sum(1 for r in registered_rows if r.core)
    adapted_rows = [r for r in registered_rows if r.has_baseline]
    adapted_count = len(adapted_rows)
    ge1_count = sum(1 for r in adapted_rows if (r.base_score or 0.0) >= 1.0)
    opt_rows = [r for r in registered_rows if r.optimized_score is not None]
    opt_ge1_count = sum(1 for r in opt_rows if (r.optimized_score or 0.0) >= 1.0)
    single_arch_count = sum(
        1 for r in registered_rows if not r.has_baseline and r.latest_manifest_run is not None
    )
    baselineized_count = sum(1 for r in registered_rows if r.baselineized)

    lines: list[str] = [
        "# 开源组件开箱优化性能看板",
        "",
        f"> - **更新时间**：`{now_str}`",
        "> - **对比架构**：`aarch64 vs x86_64`",
        f"> - **数据来源**：`config/categories.yaml` + `{results_branch}` 分支",
        "> - **状态图例**：`🟢 ≥ 1.0000`（优于或持平 x86_64）｜ `🟠 0.8500~0.9999` ｜ `🔴 < 0.8500` ｜ `⭐` 核心组件",
        "",
        "## 各领域进展汇总",
        "",
        "| 领域（英文） | 领域（中文） | 已注册 | 核心数 | 已出 Base 基线 | Base ≥ 1.0 | Optimized | Base 均分 |",
        "| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: |",
    ]

    for cat in category_order:
        cat_rows = [r for r in registered_rows if r.category == cat]
        if not cat_rows:
            continue
        label = cat_rows[0].category_label
        cat_core = sum(1 for r in cat_rows if r.core)
        cat_base = [r for r in cat_rows if r.has_baseline]
        cat_ge1 = sum(1 for r in cat_base if (r.base_score or 0.0) >= 1.0)
        cat_opt = sum(1 for r in cat_rows if r.optimized_score is not None)
        avg_score = (
            f"{sum(r.base_score for r in cat_base if r.base_score is not None) / len(cat_base):.4f}"
            if cat_base
            else "—"
        )
        lines.append(
            f"| `{cat}` | {label} | {len(cat_rows)} | {cat_core} | {len(cat_base)} | {cat_ge1} | {cat_opt} | {avg_score} |"
        )

    overall_avg = (
        f"**{sum(r.base_score for r in adapted_rows if r.base_score is not None) / len(adapted_rows):.4f}**"
        if adapted_rows
        else "—"
    )
    lines.extend(
        [
            f"| **Total** | **总计** | **{total}** | **{core_total}** | **{adapted_count}** | **{ge1_count}** | **{len(opt_rows)}** | {overall_avg} |",
            "",
            "**指标来源与口径说明**：",
            f"- **已注册**：来自 `config/categories.yaml` 与各 `case.yaml`（`enabled: true` 的 `(软件, 版本)` 总数，共 {total} 条），作为测试范围分母；**核心数**（{core_total} 款）来自 `config/dashboard.yaml`。",
            f"- **已出 Base 基线**：来自 `{results_branch}` 分支 Base 目录的 `comparison.json`，衡量已完成双架构开箱性能对比的覆盖率（当前 {adapted_count} / {total} = {_pct(adapted_count, total)}，另有 {single_arch_count} 款单架构/待对比记录）。",
            f"- **Base ≥ 1.0**：取 `comparison.json` 中非 `neutral` 指标方向归一比值（`relative_performance`）的{agg_label} ≥ 1.0，衡量开箱状态下 `aarch64` 持平或领先 `x86_64` 的比例（当前 {ge1_count} / {adapted_count} = {_pct(ge1_count, adapted_count)}）。",
            f"- **Optimized**：来自 `{results_branch}` 分支 `optimized/` 目录的 `comparison.json`，仅同口径对比 `aarch64 / x86_64`，用于跟踪优化版双架构覆盖率与相对 Base 提升（当前 {len(opt_rows)} 款，其中 ≥ 1.0：{opt_ge1_count} 款）。",
        ]
    )

    # Main section: grouped by category subsections (8 compact columns, no wrapping)
    def row_sort_key(row: DashboardRow) -> tuple[int, int, str, str]:
        if row.has_baseline:
            group = 0
        elif row.latest_manifest_run is not None:
            group = 1
        else:
            group = 2
        return (
            group,
            0 if row.core else 1,
            row.software.lower(),
            row.version,
        )

    lines.extend(["", "## 开源组件开箱性能清单"])

    for cat in category_order:
        cat_rows = [r for r in registered_rows if r.category == cat]
        if not cat_rows:
            continue
        label = cat_rows[0].category_label
        lines.extend(
            [
                "",
                f"### `{cat}` · {label}",
                "",
                "| 软件 | 版本 | 状态 | Base | Optimized | 指标 | 最近测试 | 链接 |",
                "| :--- | :--- | :--- | :---: | :---: | :---: | :---: | :--- |",
            ]
        )
        for row in sorted(cat_rows, key=row_sort_key):
            sw_display = f"⭐&nbsp;**{row.software}**" if row.core else row.software
            active_run = row.base_run or row.latest_manifest_run
            metric_count = str(row.base_run.metric_count) if row.base_run else "—"
            latest_date = _fmt_date(active_run.created_at if active_run else "")
            link = _build_report_link(
                active_run,
                report_link_mode=report_link_mode,
                repository=repository,
                results_branch=results_branch,
            )
            history_url = (history_links or {}).get((row.category, row.software, row.version))
            if history_url and row.history_count > 0:
                trend_link = f"[趋势({row.history_count})]({history_url})"
                link = f"{trend_link}&nbsp;·&nbsp;{link}" if link != "—" else trend_link
            lines.append(
                f"| {sw_display} | `{row.version}` | {row.status_text} "
                f"| {_fmt_score(row.base_score)} | {_fmt_opt_cell(row.base_score, row.optimized_score)} "
                f"| {metric_count} | {latest_date} | {link} |"
            )

    if archive_rows:
        archive_scored = sorted(
            archive_rows,
            key=lambda r: (0 if r.has_baseline else 1, r.category, r.software.lower(), r.version),
        )
        lines.extend(
            [
                "",
                "<details>",
                f"<summary>其他历史归档记录（未在当前 <code>config/categories.yaml</code> 注册或非当前默认版本，共 {len(archive_scored)} 条）</summary>",
                "",
                "| 领域 | 软件 | 版本 | 状态 | Base | Optimized | 最近测试 | 链接 |",
                "| :--- | :--- | :--- | :--- | :---: | :---: | :---: | :--- |",
            ]
        )
        for row in archive_scored:
            active_run = row.base_run or row.latest_manifest_run
            latest_date = _fmt_date(active_run.created_at if active_run else "")
            link = _build_report_link(
                active_run,
                report_link_mode=report_link_mode,
                repository=repository,
                results_branch=results_branch,
            )
            lines.append(
                f"| `{row.category}` | {row.software} | `{row.version}` | {row.status_text} "
                f"| {_fmt_score(row.base_score)} | {_fmt_opt_cell(row.base_score, row.optimized_score)} "
                f"| {latest_date} | {link} |"
            )
        lines.extend(["", "</details>"])

    lines.extend(
        [
            "",
            "---",
            "",
            "由 `python3 framework/generate_dashboard.py` 自动生成。",
            "",
        ]
    )
    return "\n".join(lines)


def build_json_payload(
    registered_rows: list[DashboardRow],
    archive_rows: list[DashboardRow],
    cfg: dict[str, Any],
    *,
    generated_at: datetime | None = None,
) -> dict[str, Any]:
    now = generated_at or datetime.now(RESULT_TIMEZONE)

    def serialize(row: DashboardRow) -> dict[str, Any]:
        return {
            "category": row.category,
            "category_label": row.category_label,
            "software": row.software,
            "version": row.version,
            "core": row.core,
            "registered": row.registered,
            "benchmark": row.benchmark,
            "status": row.status_text,
            "baselineized": row.baselineized,
            "baseline_updated_at": row.baseline_updated_at,
            "base_score": round(row.base_score, 6) if row.base_score is not None else None,
            "optimized_score": (
                round(row.optimized_score, 6) if row.optimized_score is not None else None
            ),
            "base_metric_count": row.base_run.metric_count if row.base_run else 0,
            "base_run_path": row.base_run.rel_path if row.base_run else None,
            "optimized_run_path": row.optimized_run.rel_path if row.optimized_run else None,
            "latest_created_at": (
                row.latest_manifest_run.created_at if row.latest_manifest_run else ""
            ),
            "workflow_url": (
                (row.base_run or row.latest_manifest_run).workflow_url
                if (row.base_run or row.latest_manifest_run)
                else ""
            ),
            "history_count": row.history_count,
        }

    adapted = [r for r in registered_rows if r.has_baseline]
    return {
        "generated_at": now.astimezone(RESULT_TIMEZONE).isoformat(timespec="seconds"),
        "repository": str(cfg.get("repository") or ""),
        "results_branch": str(cfg.get("results_branch", DEFAULT_RESULTS_BRANCH)),
        "aggregation": str(cfg.get("aggregation", "mean")),
        "summary": {
            "total_registered": len(registered_rows),
            "core_count": sum(1 for r in registered_rows if r.core),
            "adapted_count": len(adapted),
            "base_ge1_count": sum(1 for r in adapted if (r.base_score or 0.0) >= 1.0),
            "optimized_count": sum(1 for r in registered_rows if r.optimized_score is not None),
            "baselineized_count": sum(1 for r in registered_rows if r.baselineized),
            "archive_count": len(archive_rows),
        },
        "rows": [serialize(r) for r in registered_rows],
        "archive_rows": [serialize(r) for r in archive_rows],
    }


def history_filename(row: DashboardRow) -> str:
    safe_ver = re.sub(r"[^A-Za-z0-9._-]+", "_", row.version)
    return f"{row.software}-{safe_ver}.md"


def _fmt_number(value: Any) -> str:
    if value is None or isinstance(value, bool):
        return "—"
    try:
        num = float(value)
    except (TypeError, ValueError):
        return str(value)
    if not math.isfinite(num):
        return "—"
    if abs(num) >= 1000:
        return f"{num:,.2f}"
    if abs(num) >= 10:
        return f"{num:.2f}"
    return f"{num:.4f}"


def _fmt_datetime_short(iso_text: str) -> str:
    if not iso_text:
        return "—"
    return iso_text[:16].replace("T", " ")


def _metric_anchor(metric_name: str) -> str:
    slug = re.sub(r"[^a-z0-9]+", "-", metric_name.lower()).strip("-")
    return f"metric-{slug or 'item'}"


def _build_x_labels(runs: list[RunRecord]) -> list[str]:
    date_counts: dict[str, int] = {}
    for rec in runs:
        day = (rec.created_at or rec.run_dir)[5:10]
        date_counts[day] = date_counts.get(day, 0) + 1
    seen: dict[str, int] = {}
    x_labels: list[str] = []
    for rec in runs:
        day = (rec.created_at or rec.run_dir)[5:10]
        seen[day] = seen.get(day, 0) + 1
        label = f"{day} #{seen[day]}" if date_counts[day] > 1 else day
        x_labels.append(f'"{label}"')
    return x_labels


def _render_mermaid_xychart(
    title: str,
    x_labels: list[str],
    values: list[float],
    *,
    y_label: str = "Score (aarch64 / x86_64)",
) -> list[str]:
    min_s = min(values)
    max_s = max(values)
    y_min = max(0.0, math.floor((min(min_s, 1.0) - 0.1) * 10) / 10)
    y_max = math.ceil((max(max_s, 1.0) + 0.1) * 10) / 10
    if y_max <= y_min:
        y_max = y_min + 0.5
    safe_title = title.replace('"', "'")
    n_points = len(values)

    # Mermaid xychart-beta has no native background grid toggle; draw light-gray
    # horizontal grid lines aligned with Y-axis ticks so the red 1.0 line and blue
    # score line render on top.
    span = y_max - y_min
    if span <= 0.75:
        step = 0.05
    elif span <= 1.5:
        step = 0.1
    elif span <= 3.0:
        step = 0.2
    else:
        step = 0.5
    grid_levels: list[float] = []
    cur = round(math.ceil((y_min + 1e-9) / step) * step, 4)
    while cur < y_max - 1e-9:
        if abs(cur - 1.0) > 1e-6:
            grid_levels.append(cur)
        cur = round(cur + step, 4)

    palette = ["#d1d5db"] * len(grid_levels) + ["#dc2626", "#1d4ed8"]
    score_series = ", ".join(f"{s:.4f}" for s in values)
    ref_series = ", ".join("1.0000" for _ in range(n_points))

    grid_idx_count = len(grid_levels)
    css_rules: list[str] = []
    if grid_idx_count > 0:
        grid_sel = ", ".join(f"g.line-plot-{i} path" for i in range(grid_idx_count))
        css_rules.append(
            f"{grid_sel} {{ stroke-width: 1px !important; stroke-dasharray: 4 3; opacity: 0.75; }}"
        )
    css_rules.append(
        f"g.line-plot-{grid_idx_count} path {{ stroke-width: 1.5px !important; stroke-dasharray: 6 3; }}"
    )
    css_rules.append(
        f"g.line-plot-{grid_idx_count + 1} path {{ stroke-width: 2.5px !important; }}"
    )
    theme_css = " ".join(css_rules)

    chart_lines = [
        "```mermaid",
        (
            "%%{init: {"
            f"'themeVariables': {{'xyChart': {{'plotColorPalette': '{', '.join(palette)}'}}}}, "
            f"'themeCSS': '{theme_css}'"
            "}}%%"
        ),
        "xychart-beta",
        f'    title "{safe_title}"',
        f"    x-axis [{', '.join(x_labels)}]",
        f'    y-axis "{y_label}" {y_min:.2f} --> {y_max:.2f}',
    ]
    for level in grid_levels:
        level_series = ", ".join(f"{level:.4f}" for _ in range(n_points))
        chart_lines.append(f"    line [{level_series}]")
    chart_lines.extend(
        [
            f"    line [{ref_series}]",
            f"    line [{score_series}]",
            "```",
        ]
    )
    return chart_lines


def render_software_history_markdown(
    row: DashboardRow,
    cfg: dict[str, Any],
    *,
    report_link_mode: str = "github",
    dashboard_back_link: str = "../../DASHBOARD.md",
    generated_at: datetime | None = None,
) -> str:
    now = generated_at or datetime.now(RESULT_TIMEZONE)
    now_str = now.astimezone(RESULT_TIMEZONE).strftime("%Y-%m-%d %H:%M:%S UTC+8")
    repository = str(cfg.get("repository") or "")
    results_branch = str(cfg.get("results_branch", DEFAULT_RESULTS_BRANCH))

    base_delta = _fmt_gain(row.prev_base_score, row.base_score)
    lines: list[str] = [
        f"# {row.software} `{row.version}` 历史性能趋势",
        "",
        f"> [← 返回总览看板]({dashboard_back_link})",
        f"> - **领域**：`{row.category}` / {row.category_label}",
        f"> - **当前 Base 基线**：{_fmt_score(row.base_score)}（较上次：{base_delta}）",
        f"> - **当前 Optimized 基线**：{_fmt_score(row.optimized_score)}（相对 Base：{_fmt_gain(row.base_score, row.optimized_score)}）",
        f"> - **历史记录数**：共 {row.history_count} 次（有效 Base 双架构对比 {len(row.base_history)} 次）",
        f"> - **更新时间**：`{now_str}`",
        "",
    ]

    # Mermaid xychart-beta trend chart for scored Base runs
    x_label_by_run: dict[tuple[str, str], str] = {}
    charted_metrics: dict[str, str] = {}
    if len(row.base_history) >= 2:
        scores = [float(r.score) for r in row.base_history if r.score is not None]
        x_labels = _build_x_labels(row.base_history)
        for rec, lbl in zip(row.base_history, x_labels):
            x_label_by_run[(rec.variant, rec.run_dir)] = lbl.strip('"')
        lines.extend(
            [
                '<a id="overall-trend"></a>',
                "## 总体 Base 基线变化趋势（`aarch64 / x86_64`）",
                "",
                *_render_mermaid_xychart(
                    f"{row.software} {row.version} Overall Base Score",
                    x_labels,
                    scores,
                ),
                "",
                "> 注：蓝色折线为历次 Base 综合得分，红色水平参考线为 `1.0000`（`aarch64` 与 `x86_64` 持平线）。",
                "",
            ]
        )

        # Per-metric trend charts for metrics present in >= 2 runs
        latest_metric_names = (
            sorted(row.base_run.metrics_snapshot.keys()) if row.base_run else []
        )
        per_metric_series: list[tuple[str, list[RunRecord], list[float], str]] = []
        for m_name in latest_metric_names:
            m_runs: list[RunRecord] = []
            m_vals: list[float] = []
            m_unit = ""
            for rec in row.base_history:
                m_data = rec.metrics_snapshot.get(m_name)
                if not m_data:
                    continue
                rel = m_data.get("relative_performance")
                if rel is None or isinstance(rel, bool):
                    continue
                m_runs.append(rec)
                m_vals.append(float(rel))
                m_unit = str(m_data.get("unit") or m_unit)
            if len(m_vals) >= 2:
                per_metric_series.append((m_name, m_runs, m_vals, m_unit))

        if per_metric_series:
            lines.extend([f"## 单个指标变化趋势（共 {len(per_metric_series)} 项）", ""])
            for m_name, m_runs, m_vals, m_unit in per_metric_series:
                anchor = _metric_anchor(m_name)
                charted_metrics[m_name] = anchor
                m_x_labels = _build_x_labels(m_runs)
                latest_v = m_vals[-1]
                prev_v = m_vals[-2]
                m_delta = _fmt_gain(prev_v, latest_v)
                unit_note = f"（单位：<code>{m_unit}</code>）" if m_unit else ""
                lines.extend(
                    [
                        f'<a id="{anchor}"></a>',
                        "<details>",
                        f"<summary><code>{m_name}</code>{unit_note} — 最新 {latest_v:.4f}（较上次 {m_delta}）</summary>",
                        "",
                        *_render_mermaid_xychart(
                            f"{m_name}",
                            m_x_labels,
                            m_vals,
                            y_label="Ratio (aarch64 / x86_64)",
                        ),
                        "",
                        "</details>",
                        "",
                    ]
                )

    # Full chronological run table (newest first)
    lines.extend(
        [
            "## 历次跑测记录",
            "",
            "| 时间（UTC+8） | 图表节点 | 口径 | 架构 | 综合得分 | 较上次变化 | 指标数 | 报告 / 流水线 |",
            "| :--- | :---: | :---: | :--- | :---: | :---: | :---: | :--- |",
        ]
    )

    prev_score_by_run_id: dict[tuple[str, str], float | None] = {}
    for variant_runs in (row.base_history, row.optimized_history):
        prev_val: float | None = None
        for rec in variant_runs:
            prev_score_by_run_id[(rec.variant, rec.run_dir)] = prev_val
            prev_val = rec.score

    for rec in reversed(row.all_runs):
        arches = ", ".join(rec.architectures) if rec.architectures else "—"
        prev_val = prev_score_by_run_id.get((rec.variant, rec.run_dir))
        delta = _fmt_gain(prev_val, rec.score) if rec.score is not None else "—"
        metric_str = str(rec.metric_count) if rec.score is not None else "—"
        chart_node = x_label_by_run.get((rec.variant, rec.run_dir))
        chart_cell = f"[`{chart_node}`](#overall-trend)" if chart_node else "—"
        link = _build_report_link(
            rec,
            report_link_mode=report_link_mode,
            repository=repository,
            results_branch=results_branch,
        )
        lines.append(
            f"| `{_fmt_datetime_short(rec.created_at or rec.run_dir)}` | {chart_cell} | `{rec.variant}` | `{arches}` "
            f"| {_fmt_score(rec.score)} | {delta} | {metric_str} | {link} |"
        )

    lines.extend(
        [
            "",
            "---",
            "",
            "由 `python3 framework/generate_dashboard.py` 自动生成。",
            "",
        ]
    )
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Generate a Markdown performance dashboard overview from repository history."
    )
    parser.add_argument("--root", type=Path, default=ROOT, help="Repository root directory")
    parser.add_argument(
        "--config",
        type=Path,
        default=None,
        help="Optional dashboard config YAML (default: config/dashboard.yaml)",
    )
    parser.add_argument(
        "--results-ref",
        default=DEFAULT_RESULTS_BRANCH,
        help="Git ref containing performance-results history (default: performance-results)",
    )
    parser.add_argument(
        "--results-dir",
        type=Path,
        default=None,
        help="Local directory containing performance-results history (overrides --results-ref)",
    )
    parser.add_argument(
        "--output",
        type=Path,
        default=ROOT / "DASHBOARD.md",
        help="Output Markdown path (default: DASHBOARD.md)",
    )
    parser.add_argument(
        "--history-dir",
        type=Path,
        default=None,
        help="Optional directory to write per-software historical trend Markdown files",
    )
    parser.add_argument(
        "--history-software",
        action="append",
        default=[],
        help="Optional software name(s) to restrict --history-dir generation",
    )
    parser.add_argument(
        "--json-output",
        type=Path,
        default=None,
        help="Optional JSON summary output path",
    )
    parser.add_argument(
        "--readme",
        type=Path,
        default=None,
        help="Optional README.md path to sync the summary block between DASHBOARD markers",
    )
    parser.add_argument(
        "--repository",
        default=None,
        help="Optional GitHub repository (owner/repo); defaults to GITHUB_REPOSITORY, config, or git origin",
    )
    parser.add_argument(
        "--report-link-mode",
        choices=("github", "relative"),
        default="github",
        help="Link style for combined-report.md (github for main branch, relative for results branch)",
    )
    args = parser.parse_args()

    registered_rows, archive_rows, category_order, cfg = collect_dashboard_rows(
        args.root,
        results_ref=None if args.results_dir is not None else args.results_ref,
        results_dir=args.results_dir,
        config_path=args.config,
        cli_repository=args.repository,
    )

    history_links: dict[tuple[str, str, str], str] = {}
    if args.history_dir is not None:
        selected = {name.lower() for name in args.history_software}
        args.history_dir.mkdir(parents=True, exist_ok=True)
        out_parent = args.output.resolve().parent
        hist_dir_resolved = args.history_dir.resolve()
        for row in registered_rows:
            if row.history_count == 0:
                continue
            if selected and row.software.lower() not in selected:
                continue
            fname = history_filename(row)
            dest = args.history_dir / fname
            try:
                back_link = Path(
                    Path(
                        ".." if hist_dir_resolved.parent == out_parent else "../.."
                    )
                    / args.output.name
                ).as_posix()
                rel_link = (hist_dir_resolved / fname).relative_to(out_parent).as_posix()
            except ValueError:
                back_link = args.output.name
                rel_link = (args.history_dir / fname).as_posix()
            dest.write_text(
                render_software_history_markdown(
                    row,
                    cfg,
                    report_link_mode=args.report_link_mode,
                    dashboard_back_link=back_link,
                ),
                encoding="utf-8",
            )
            history_links[(row.category, row.software, row.version)] = rel_link

    markdown = render_markdown(
        registered_rows,
        archive_rows,
        category_order,
        cfg,
        report_link_mode=args.report_link_mode,
        history_links=history_links,
    )
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(markdown, encoding="utf-8")

    if args.readme is not None:
        summary_block = render_readme_summary_markdown(
            registered_rows,
            category_order,
            cfg,
            dashboard_link=args.output.name,
        )
        update_readme_summary(args.readme, summary_block)

    if args.json_output is not None:
        payload = build_json_payload(registered_rows, archive_rows, cfg)
        args.json_output.parent.mkdir(parents=True, exist_ok=True)
        args.json_output.write_text(
            json.dumps(payload, ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8",
        )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
