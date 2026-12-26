#!/usr/bin/env python3
"""把一次正式运行的 `normalized_result.json` 渲染成用例 README 的「实测结果」一节。

背景：此前的流程在测试成功后只在 README 里维护指标定义表与产物清单，读者拿不到
任何实测数值。本脚本补上这一环：只要一次正式运行（Blue 或独立入口）成功，
就用它的 `normalized_result.json` 把**全部指标值**（不截断、不补零、不改写）
连同运行环境与证据出处写到 README 的最后面。

生成段是幂等的：内容位于 `<!-- MEASURED-RESULTS:BEGIN -->` 与
`<!-- MEASURED-RESULTS:END -->` 之间，重复运行会整段替换，不会叠加。

用法（单个用例）::

    python3 framework/render_readme_results.py \
        --results <运行目录>/x86_64/normalized_result.json \
        --case software/Bigdata/celeborn \
        --repo mryanzhicong/boostkit-performance-evaluation

`--results` 也可以直接给运行目录（内含 `<arch>/normalized_result.json`），脚本会对
发现的每个架构各渲染一节；文件路径按结果分支的目录形态
`<分类>/<软件>/<版本>/[optimized/]<时间戳>_<run-id>/<架构>/normalized_result.json`
命名时，运行时间与 run id 会从路径自动解析。`--stdout` 只打印不落盘；
`--replace-existing` 用于把 README 里已有的手写「实测结果」整段替换为生成段。
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

from reporting import direction_label

SECTION_BEGIN = "<!-- MEASURED-RESULTS:BEGIN -->"
SECTION_END = "<!-- MEASURED-RESULTS:END -->"
SECTION_HEADING = "## 实测结果"
NO_NUMBER_BULLET = "- **无基准数字**：本 README 不写任何未经产物验证的数值。"
NO_NUMBER_REPLACEMENT = (
    "- **实测数字**：本 README 的实测数值全部来自文末「实测结果」一节引用的正式运行产物"
    "（`normalized_result.json`），未经产物验证的数值仍然不写。"
)
ARCH_SEGMENTS = ("x86_64", "aarch64")
RUN_DIR_PATTERN = re.compile(
    r"^(?P<ts>\d{4}-\d{2}-\d{2}-\d{2}-\d{2}-\d{2})_(?P<run>\d+)-(?P<attempt>\d+)$"
)


def _cell(value: object) -> str:
    if value is None:
        return "N/A"
    if isinstance(value, bool):
        return "true" if value else "false"
    if isinstance(value, float):
        text = repr(value)
    else:
        text = str(value)
    return text.replace("|", "\\|").replace("\r\n", "<br>").replace("\n", "<br>")


def _markdown_table(headers: tuple[str, ...], rows: list[list[object]]) -> list[str]:
    lines = ["| " + " | ".join(headers) + " |", "|" + "|".join(["---"] * len(headers)) + "|"]
    for row in rows:
        lines.append("| " + " | ".join(_cell(value) for value in row) + " |")
    lines.append("")
    return lines


def _natural_key(text: object) -> list[object]:
    text = str(text)
    return [int(part) if part.isdigit() else part.casefold() for part in re.split(r"(\d+)", text)]


def _format_value(value: object) -> object:
    if isinstance(value, bool):
        return "true" if value else "false"
    if isinstance(value, float):
        return repr(value)
    if value is None or value == "":
        return "N/A"
    return value


def _single_metric_rows(
    metrics: dict, names: list[str], *, with_group: bool
) -> list[list[object]]:
    rows = []
    for name in names:
        metric = metrics[name]
        group = metric.get("group") if isinstance(metric, dict) else None
        subgroup = metric.get("subgroup") if isinstance(metric, dict) else None
        group_label = str(group or "")
        if subgroup:
            group_label = f"{group_label}/{subgroup}"
        row: list[object] = [name]
        if with_group:
            row.append(group_label or "N/A")
        row.extend([_format_value(metric.get("value")), metric.get("unit", ""), direction_label(metric.get("direction"))])
        rows.append(row)
    return rows


def _matrix_metric_groups_local(metrics: dict, metric_names: list[str]) -> tuple[dict[str, dict], list[str]]:
    """Collect declarative matrix metrics; fall back to ordinary metrics on bad metadata."""
    groups: dict[str, dict] = {}
    other_names: list[str] = []
    for name in metric_names:
        metric = metrics.get(name)
        matrix = metric.get("matrix") if isinstance(metric, dict) else None
        if not isinstance(matrix, dict):
            other_names.append(name)
            continue
        group = matrix.get("group")
        row = matrix.get("row")
        column = matrix.get("column")
        row_label = matrix.get("row_label")
        column_order = matrix.get("column_order")
        if (
            not isinstance(group, str)
            or not group
            or isinstance(row, bool)
            or not isinstance(row, (int, float, str))
            or row == ""
            or not isinstance(column, str)
            or not column
            or not isinstance(row_label, str)
            or not row_label
            or not isinstance(column_order, list)
        ):
            other_names.append(name)
            continue
        group_data = groups.setdefault(
            group,
            {"row_label": row_label, "column_order": column_order, "single_note": matrix.get("single_note"), "rows": {}},
        )
        row_data = group_data["rows"].setdefault(row, {})
        row_data.setdefault(column, metric)
    return groups, other_names


def _matrix_markdown_tables(groups: dict[str, dict]) -> list[str]:
    """Render declarative matrix metrics as plain markdown tables."""
    lines: list[str] = []
    for group, table in groups.items():
        rows_by_key = table["rows"]
        columns = [column for column in table["column_order"] if any(
            column in row for row in rows_by_key.values()
        )]
        columns.extend(sorted({column for row in rows_by_key.values() for column in row} - set(columns)))
        units = []
        for column in columns:
            unit = next(
                (row[column].get("unit", "") for row in rows_by_key.values() if column in row),
                "",
            )
            units.append(f"（{unit}）" if unit else "")
        lines.extend([f"#### {group}", ""])
        headers = (table["row_label"], *(f"{column}{unit}" for column, unit in zip(columns, units)))
        rows = []
        for row_key in sorted(rows_by_key, key=_natural_key):
            cells = [row_key]
            for column in columns:
                metric = rows_by_key[row_key].get(column)
                cells.append(_format_value(metric.get("value")) if metric else "N/A")
            rows.append(cells)
        lines.extend(_markdown_table(headers, rows))
        note = table.get("single_note")
        if isinstance(note, str) and note:
            lines.extend([f"> {note}", ""])
    return lines


def _result_provenance(
    result: dict, result_path: Path, repo: str | None,
    source_prefix: Path | None, source_display: str | None,
) -> list[str]:
    lines = []
    build_info = result.get("build_info") or {}
    system_info = result.get("system_info") or {}
    parameters = result.get("parameters") or {}
    variant_info = parameters.get("build_variant")
    test_tools = result.get("test_tools") or {}

    run_id = str(result.get("run_id") or build_info.get("run_id") or "unknown")
    match = RUN_DIR_PATTERN.match(result_path.parent.name)
    if not match:
        # allow the file itself to sit directly in the run directory
        match = RUN_DIR_PATTERN.match(result_path.parent.parent.name)
    if match:
        stamp = match.group("ts")
        local = (
            f"{stamp[0:4]}-{stamp[5:7]}-{stamp[8:10]} "
            f"{stamp[11:13]}:{stamp[14:16]}:{stamp[17:19]} (UTC+8)"
        )
        lines.append(f"- 运行：`{run_id}`（结果目录时间 {local}）")
        if repo:
            lines.append(
                f"- 工作流：https://github.com/{repo}/actions/runs/{match.group('run')}"
                f"（attempt {match.group('attempt')}）"
            )
    else:
        lines.append(f"- 运行：`{run_id}`")
    recorded_at = build_info.get("recorded_at")
    if recorded_at:
        lines.append(f"- 版本记录时间：`{recorded_at}`")
    lines.append(
        f"- 版本：请求 `{build_info.get('requested_version', result.get('version', 'N/A'))}`"
        f" / 实际 `{build_info.get('actual_version', 'N/A')}`"
    )
    status_bits = []
    if result.get("status"):
        status_bits.append(f"status=`{result['status']}`")
    if result.get("cleanup_status"):
        status_bits.append(f"cleanup_status=`{result['cleanup_status']}`")
    if status_bits:
        lines.append("- 状态：" + "，".join(status_bits))
    arch = result.get("architecture") or result_path.parent.name
    lines.append(f"- 架构：`{arch}`")
    if isinstance(variant_info, dict) and variant_info:
        summary = "、".join(f"{key}={_plain(value)}" for key, value in sorted(variant_info.items()))
        lines.append(f"- 构建变体：{summary}")
    elif parameters.get("variant"):
        lines.append(f"- 构建变体：`{parameters['variant']}`")
    cpu_bits = []
    if system_info.get("cpu_model"):
        cpu_bits.append(f"CPU {system_info['cpu_model']}")
    if system_info.get("cpu_count"):
        cpu_bits.append(f"{system_info['cpu_count']} 逻辑核")
    numa = system_info.get("numa")
    if isinstance(numa, str) and numa.strip():
        cpu_bits.append("NUMA " + numa.strip().splitlines()[0])
    host_bits = []
    if cpu_bits:
        host_bits.append("；".join(cpu_bits))
    if system_info.get("platform"):
        host_bits.append(str(system_info["platform"]))
    if system_info.get("kernel"):
        host_bits.append(f"内核 {system_info['kernel']}")
    if host_bits:
        lines.append("- 环境：" + "；".join(host_bits))
    if test_tools:
        tool_bits = []
        for name in sorted(test_tools):
            tool = test_tools[name]
            if isinstance(tool, dict):
                version = tool.get("version") or tool.get("revision") or ""
            else:
                version = str(tool)
            tool_bits.append(f"{name} {version}".strip())
        lines.append("- 测试工具：" + "、".join(tool_bits))
    if source_prefix is not None:
        try:
            relative = result_path.resolve().relative_to(Path(source_prefix).resolve()).as_posix()
        except ValueError:
            relative = result_path.as_posix()
        origin = f"{source_display}{relative}" if source_display else relative
    else:
        origin = result_path.as_posix()
    lines.append(f"- 数据出处：`normalized_result.json`（{origin}）")
    return lines


def _plain(value: object) -> str:
    text = str(value)
    return text.replace("\n", " ") if isinstance(value, str) else text


def _metric_count_note(metrics: dict) -> str:
    return f"指标总数：{len(metrics)} 项（全部列出，无截断）"


def render_result(
    result: dict, result_path: Path, repo: str | None,
    source_prefix: Path | None = None, source_display: str | None = None,
) -> list[str]:
    """Render one architecture's measured metrics as markdown lines."""
    metrics = result.get("metrics") or {}
    if not isinstance(metrics, dict) or not metrics:
        raise ValueError(f"normalized result has no metrics: {result_path}")
    lines: list[str] = []
    arch = str(result.get("architecture") or result_path.parent.name)
    variant = "base"
    parameters = result.get("parameters") or {}
    if isinstance(parameters.get("build_variant"), dict):
        variant = str(parameters["build_variant"].get("variant") or "base")
    elif parameters.get("variant"):
        variant = str(parameters["variant"])
    lines.append(f"### {arch} · {variant} 变体")
    lines.append("")
    lines.extend(_result_provenance(result, result_path, repo, source_prefix, source_display))
    lines.append("")
    lines.append(_metric_count_note(metrics))
    lines.append("")

    names = sorted(metrics, key=_natural_key)
    matrix_groups, other_names = _matrix_metric_groups_local(metrics, names)
    if matrix_groups:
        lines.extend(_matrix_markdown_tables(matrix_groups))

    grouped: dict[str, list[str]] = {}
    ungrouped: list[str] = []
    for name in other_names:
        metric = metrics[name]
        group = metric.get("group") if isinstance(metric, dict) else None
        if isinstance(group, str) and group:
            grouped.setdefault(group, []).append(name)
        else:
            ungrouped.append(name)
    multi_groups = {group: names for group, names in grouped.items() if len(names) >= 2}
    for group in sorted(multi_groups, key=_natural_key):
        group_names = sorted(multi_groups[group], key=_natural_key)
        lines.extend([f"#### {group}", ""])
        lines.extend(
            _markdown_table(
                ("指标", "数值", "单位", "优化方向"),
                _single_metric_rows(metrics, group_names, with_group=False),
            )
        )
    merged = {group: names[0] for group, names in grouped.items() if len(names) == 1}
    if merged:
        ordered = sorted(merged, key=_natural_key)
        lines.extend(["#### 分组单项指标", ""])
        lines.extend(
            _markdown_table(
                ("指标", "分组", "数值", "单位", "优化方向"),
                _single_metric_rows(metrics, [merged[group] for group in ordered], with_group=True),
            )
        )
    if ungrouped:
        lines.extend(["#### 其他指标", ""])
        lines.extend(
            _markdown_table(
                ("指标", "数值", "单位", "优化方向"),
                _single_metric_rows(metrics, sorted(ungrouped, key=_natural_key), with_group=False),
            )
        )
    return lines


def render_section(
    results: list[tuple[dict, Path]], repo: str | None,
    source_prefix: Path | None = None, source_display: str | None = None,
) -> str:
    if not results:
        raise ValueError("no normalized results to render")
    lines = [
        SECTION_BEGIN,
        SECTION_HEADING,
        "",
        "> 本节由 `framework/render_readme_results.py` 从正式运行产物 `normalized_result.json`",
        "> 生成：全部指标值取自产物原文，不截断、不补零、不手工改动；重新生成命令见节尾。",
        "",
    ]
    for result, result_path in results:
        lines.extend(render_result(result, result_path, repo, source_prefix, source_display))
        lines.append("")
    lines.extend(
        [
            "重新生成：",
            "",
            "```bash",
            "python3 framework/render_readme_results.py --case <用例目录> \\",
            "  --results <运行目录>/normalized_result.json \\",
            "  --repo <owner/name>",
            "```",
            SECTION_END,
            "",
        ]
    )
    return "\n".join(lines).rstrip() + "\n"


def update_readme(readme_path: Path, section: str, *, replace_existing: bool = False) -> str:
    """Insert or replace the generated section in a case README.

    Returns a short action string describing what happened.
    """
    text = readme_path.read_text(encoding="utf-8")
    if SECTION_BEGIN in text or SECTION_END in text:
        if SECTION_BEGIN not in text or SECTION_END not in text:
            raise ValueError(f"{readme_path}: section markers are unbalanced")
        start = text.index(SECTION_BEGIN)
        end = text.index(SECTION_END) + len(SECTION_END)
        updated = text[:start] + section.rstrip("\n") + "\n" + text[end:]
        action = "replaced generated section"
    elif SECTION_HEADING in text:
        if not replace_existing:
            return "skipped: existing measured-results heading (use --replace-existing to regenerate)"
        start = text.index(SECTION_HEADING)
        following = text.find("\n## ", start + 1)
        end = len(text) if following == -1 else following + 1
        updated = text[:start] + section.rstrip("\n") + "\n" + text[end:]
        action = "replaced existing heading section"
    else:
        if not text.endswith("\n"):
            text += "\n"
        updated = text + "\n" + section.rstrip("\n") + "\n"
        action = "appended section"
    if NO_NUMBER_BULLET in updated:
        updated = updated.replace(NO_NUMBER_BULLET, NO_NUMBER_REPLACEMENT)
    readme_path.write_text(updated, encoding="utf-8")
    return action


def collect_results(paths: list[Path]) -> list[tuple[dict, Path]]:
    results: list[tuple[dict, Path]] = []
    for path in paths:
        if path.is_dir():
            candidates = sorted(
                child for child in path.rglob("normalized_result.json") if child.is_file()
            )
            if not candidates:
                raise ValueError(f"no normalized_result.json under {path}")
        else:
            candidates = [path]
        for candidate in candidates:
            payload = json.loads(candidate.read_text(encoding="utf-8"))
            if not isinstance(payload, dict):
                raise ValueError(f"invalid normalized result: {candidate}")
            results.append((payload, candidate))
    order = {"aarch64": 0, "x86_64": 1}
    results.sort(key=lambda item: order.get(str(item[0].get("architecture")), 2))
    return results


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument(
        "--results", required=True, action="append", type=Path,
        help="normalized_result.json file or run directory (repeatable)",
    )
    parser.add_argument("--case", type=Path, help="case directory that owns README.md")
    parser.add_argument("--repo", help="owner/name used to build the workflow run URL")
    parser.add_argument("--stdout", action="store_true", help="print the section instead of writing")
    parser.add_argument("--replace-existing", action="store_true",
                        help="replace an existing hand-written 实测结果 heading section")
    parser.add_argument("--source-prefix", type=Path, default=None,
                        help="staging root to strip from the provenance path")
    parser.add_argument("--source-display", default=None,
                        help="display prefix prepended to the stripped provenance path")
    args = parser.parse_args(argv)

    results = collect_results(args.results)
    if args.stdout:
        sys.stdout.write(
            render_section(results, args.repo, args.source_prefix, args.source_display)
        )
        return 0
    if args.case is None:
        first = results[0][0]
        case_dir = Path("software") / str(first.get("category")) / str(first.get("software"))
    else:
        case_dir = args.case
    readme_path = case_dir / "README.md"
    if not readme_path.is_file():
        raise SystemExit(f"README not found: {readme_path}")
    section = render_section(results, args.repo, args.source_prefix, args.source_display)
    action = update_readme(readme_path, section, replace_existing=args.replace_existing)
    print(f"{readme_path}: {action}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
