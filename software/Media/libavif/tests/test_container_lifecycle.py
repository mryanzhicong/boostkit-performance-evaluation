"""Offline contract tests for the libavif case.

They run without Docker, without a libavif/AOM build and without the YUV
archive, so a silent regression in the container wiring, the sampling contract,
the strict parser or the case registration fails in a plain ``pytest`` run.
"""

from __future__ import annotations

import json
import hashlib
import importlib.util
import os
import re
import subprocess
import sys
from pathlib import Path

import pytest

CASE_DIR = Path(__file__).resolve().parents[1]
REPO_ROOT = CASE_DIR.parents[2]
COMMON = CASE_DIR / "scripts" / "common.sh"
DISPATCH = CASE_DIR / "scripts" / "builders" / "dispatch.sh"
BASE = CASE_DIR / "scripts" / "builders" / "base.sh"
OPTIMIZED = CASE_DIR / "scripts" / "builders" / "optimized.sh"
TEST_STAGE = CASE_DIR / "scripts" / "stages" / "test.sh"
HARNESS = CASE_DIR / "scripts" / "harness" / "bench_encode.py"
PARSER = CASE_DIR / "scripts" / "results" / "parse_benchmark.py"
MANIFEST = CASE_DIR / "fixtures" / "media.json"
CASE_YAML = CASE_DIR / "case.yaml"
STANDALONE = CASE_DIR / "libavif_test.sh"

SAMPLES = 5

PINNING_TOKENS = ("taskset", "numactl", "sched_setaffinity", "membind", "SchedSetaffinity")

SHELL_FILES = sorted(path for path in CASE_DIR.rglob("*.sh"))


def manifest_document() -> dict:
    return json.loads(MANIFEST.read_text(encoding="utf-8"))


# ---------------------------------------------------------------------------
# case wiring
# ---------------------------------------------------------------------------


def test_case_declares_the_four_stages_and_timeout() -> None:
    text = CASE_YAML.read_text(encoding="utf-8")
    for stage in ("build", "start", "test", "stop"):
        assert re.search(rf"^\s{{4}}{stage}:\s*$", text, re.MULTILINE), stage
    assert "timeout_minutes: 900" in text
    assert "category: Media" in text
    assert '  - "0.9.3"' in text


def test_case_publishes_the_expected_outputs_and_metric() -> None:
    text = CASE_YAML.read_text(encoding="utf-8")
    for output in ("build_variant.json", "benchmark_encode.txt", "benchmark_libavif.json",
                   "result_bench-libavif.csv"):
        assert output in text
    assert "name_path: source_name" in text
    assert "value_path: value" in text
    assert "unit: ms" in text
    assert "direction: lower_is_better" in text


def test_case_tree_is_complete() -> None:
    for path in (
        CASE_YAML,
        CASE_DIR / "README.md",
        STANDALONE,
        MANIFEST,
        COMMON,
        DISPATCH,
        BASE,
        OPTIMIZED,
        TEST_STAGE,
        CASE_DIR / "scripts" / "stages" / "start.sh",
        CASE_DIR / "scripts" / "stages" / "stop.sh",
        HARNESS,
        PARSER,
    ):
        assert path.is_file(), path


def test_case_is_registered_in_the_media_category_and_workflows() -> None:
    categories = (REPO_ROOT / "config" / "categories.yaml").read_text(encoding="utf-8")
    media_block = categories.split("Media:", 1)[1].splitlines()
    assert any(line.strip() == "- libavif" for line in media_block[:6]), media_block[:6]
    for workflow in (
        ".github/workflows/performance-test-blue.yml",
        ".github/workflows/performance-test.yml",
        ".github/workflows/development-performance-test.yml",
        ".github/workflows/compare-existing-results.yml",
    ):
        text = (REPO_ROOT / workflow).read_text(encoding="utf-8")
        assert re.search(r"^\s*-\s*libavif\s*$", text, re.MULTILINE), workflow


# ---------------------------------------------------------------------------
# container runtime block
# ---------------------------------------------------------------------------


def test_generated_container_block_is_present_and_complete() -> None:
    text = COMMON.read_text(encoding="utf-8")
    assert "# >>> container-runtime:begin" in text
    assert "# >>> container-runtime:end" in text
    for function in (
        "require_libavif_docker",
        "prepare_libavif_container_image",
        "start_libavif_container",
        "check_libavif_container",
        "libavif_container_exec",
        "remove_libavif_container",
    ):
        assert f"{function}()" in text, function


def test_container_block_mounts_read_only_media_and_labels_the_run() -> None:
    text = COMMON.read_text(encoding="utf-8")
    assert "libavif_media_mount_args()" in text
    assert 'target=${LIBAVIF_MEDIA_CONTAINER_DIR},readonly' in text
    assert "boostkit.libavif.run-id" in text
    assert "--network=host" in text
    assert "LIBAVIF_CONTAINER_EXTRA_ARGS" in text


def test_no_cpu_or_memory_pinning_anywhere() -> None:
    for path in [COMMON, DISPATCH, BASE, OPTIMIZED, TEST_STAGE, HARNESS, PARSER, STANDALONE]:
        text = path.read_text(encoding="utf-8")
        for token in PINNING_TOKENS:
            assert token not in text, f"{path.name} must not contain {token}"


def test_sampling_defaults_and_pinned_archives() -> None:
    text = COMMON.read_text(encoding="utf-8")
    assert 'LIBAVIF_WARMUPS="${LIBAVIF_WARMUPS:-1}"' in text
    assert 'LIBAVIF_SAMPLES="${LIBAVIF_SAMPLES:-20}"' in text
    assert 'LIBAVIF_STATISTIC="mean"' in text
    assert 'LIBAVIF_ARCHIVE_SHA256="bcd9a1f57f982a9615eb7e2faf87236dc88eb1d0c886f3471c7440ead605060d"' in text
    assert 'AOM_ARCHIVE_SHA256="34132ae827c469a223fe5fbb0e42ac342539649cf2b97764c9912d7333d79169"' in text
    assert "gitcode.com/boostkit/libavif.git" in text


def test_every_shell_file_parses() -> None:
    for script in SHELL_FILES:
        result = subprocess.run(
            ["bash", "-n", str(script)], capture_output=True, text=True, check=False
        )
        assert result.returncode == 0, f"{script}: {result.stderr}"


def test_optimized_variant_builds_the_upstream_stock_source_off_aarch64(tmp_path: Path) -> None:
    """A non-aarch64 target builds stock and marks the tuning as not effective."""
    # arm64 spellings stay on the tuned route; everything else takes the stock leg.
    mapping = subprocess.run(
        [
            "bash", "--noprofile", "--norc", "-c",
            'source "$1"; source "$2"; for arch in aarch64 arm64 x86_64 amd64; do '
            'EXPECTED_ARCH="${arch}" libavif_optimized_is_aarch64 && echo "${arch}=tuned" '
            '|| echo "${arch}=stock"; done',
            "bash", str(COMMON), str(OPTIMIZED),
        ],
        env={**os.environ, "LIBAVIF_BUILD_JOBS": "8"},
        capture_output=True,
        text=True,
        check=False,
    )
    assert mapping.returncode == 0, mapping.stdout + mapping.stderr
    assert mapping.stdout.strip().splitlines() == [
        "aarch64=tuned", "arm64=tuned", "x86_64=stock", "amd64=stock",
    ]

    environment = {
        "PATH": "/usr/local/bin:/usr/bin:/bin",
        "PERF_WORK_DIR": str(tmp_path / "work"),
        "RESULTS_DIR": str(tmp_path / "results"),
        "PERF_RUN_ID": "test-run",
        "EXPECTED_ARCH": "x86_64",
        # nproc is Linux-only; pin the job count so the test does not depend on it.
        "LIBAVIF_BUILD_JOBS": "8",
    }
    # The stock leg reuses the base builder, so stubbing it keeps this test
    # offline while still exercising the notice and the provenance document.
    script = (
        f"source {DISPATCH}; "
        "build_libavif_base() { log_message 'stub: upstream stock build'; return 0; }; "
        "PERF_VARIANT=optimized; build_libavif"
    )
    result = subprocess.run(
        ["bash", "--noprofile", "--norc", "-c", script],
        env=environment,
        capture_output=True,
        text=True,
        check=False,
    )
    assert result.returncode == 0, result.stdout + result.stderr
    assert "NOTICE:" in result.stdout
    assert "aarch64-only" in result.stdout
    assert "stub: upstream stock build" in result.stdout

    document = json.loads((tmp_path / "results" / "build_variant.json").read_text(encoding="utf-8"))
    assert document["variant"] == "optimized"
    assert document["software"] == "libavif"
    assert document["version"] == "0.9.3"
    assert document["architecture"] == "x86_64"
    assert document["run_id"] == "test-run"
    assert document["source"]["mode"] == "upstream-stock"
    assert document["optimization"]["kind"] == "none-on-this-architecture"
    assert document["optimization"]["tuned_paths_effective"] is False
    assert "aarch64-only" in document["optimization"]["reason"]
    assert [patch["applied"] for patch in document["optimization"]["patches"]] == [False, False]
    assert document["parameters"]["variant"] == "optimized"


def test_optimized_patches_are_vendored_with_pinned_provenance() -> None:
    text = COMMON.read_text(encoding="utf-8")
    for name in (
        "libavif-0.9.3-aarch64-rgb8-yuv420-png-fast-read.patch",
        "aom-3.2.0-aarch64-lifecycle-deblock.patch",
    ):
        patch = CASE_DIR / "patches" / name
        assert patch.is_file(), patch
        digest = hashlib.sha256(patch.read_bytes()).hexdigest()
        assert f'"{digest}"' in text, f"{name} sha256 is not pinned in common.sh"
        assert f'"{patch.stat().st_size}"' in text, f"{name} size is not pinned in common.sh"


def test_optimized_builder_proves_the_patched_code_reached_the_binaries() -> None:
    """Source greps are not enough: the builder also checks generated artefacts."""
    text = OPTIMIZED.read_text(encoding="utf-8")
    for marker in (
        'sed "s/\\r$//" "$2" | patch -p1 --forward --fuzz=0',
        'grep -q "DEFINE_LPF_HORIZONTAL_DUAL(aom_lpf_horizontal_4)"',
        'grep -q "aom_lpf_${direction}_${taps}_dual_neon"',
        'grep -qE "[Tt] ${symbol}$"',
        'grep -qE "[[:space:]]ld3[[:space:]]"',
        "probe_encoded_sha256",
        "source_mode",
    ):
        assert marker in text, marker


def test_variant_results_and_work_directories_are_separate(tmp_path: Path) -> None:
    for variant, suffix, results_suffix in (
        ("base", "", "/0.9.3/unit-test"),
        ("optimized", "-arm-opt", "/0.9.3/optimized/unit-test"),
    ):
        result = subprocess.run(
            [
                "bash", "--noprofile", "--norc", "-c",
                'source "$1"; configure_runtime_paths; printf "%s\\n%s\\n" "$RESULTS_DIR" "$LIBAVIF_SRC_DIR"',
                "bash", str(COMMON),
            ],
            env={
                **os.environ,
                "PERF_VARIANT": variant,
                "PERF_RUN_ID": "unit-test",
                "PERF_WORK_DIR": str(tmp_path),
                "RESULTS_DIR": "",
                "LIBAVIF_BUILD_JOBS": "8",
            },
            capture_output=True,
            text=True,
            check=False,
        )
        assert result.returncode == 0, result.stderr
        results_dir, source_dir = result.stdout.strip().splitlines()
        assert results_dir.endswith(results_suffix), results_dir
        assert source_dir.endswith(f"libavif-0.9.3{suffix}"), source_dir


# ---------------------------------------------------------------------------
# media manifest
# ---------------------------------------------------------------------------


def test_media_manifest_declares_three_videos_and_six_scenarios() -> None:
    document = manifest_document()
    assert document["resolution"] == "1920x1080"
    assert document["codec"] == "aom 3.2.0"
    assert document["native_threads"] == 8
    videos = document["videos"]
    assert set(videos) == {"BQTerrace", "Film2012", "messi"}
    for name, video in videos.items():
        assert {"filename", "alternate_filenames", "bytes", "frames"} <= set(video), name
        assert video["filename"].endswith(".yuv"), name
        assert isinstance(video["alternate_filenames"], list), name
        assert video["bytes"] == video["frames"] * 1920 * 1080 * 3 // 2, name
        assert re.fullmatch(r"[0-9a-f]{64}", video["sha256"]), name
    scenarios = document["scenarios"]
    assert len(scenarios) == 6
    assert [scenario["name"] for scenario in scenarios] == [
        "BQTerrace_qp20_c8", "BQTerrace_qp32_c8",
        "Film2012_qp20_c8", "Film2012_qp32_c8",
        "messi_qp20_c8", "messi_qp32_c8",
    ]
    for scenario in scenarios:
        assert scenario["qp"] in (20, 32)
        assert scenario["group"] == "AV1编码"
        assert scenario["video"] in videos
    assert document["encoder_options"][:6] == ["--codec", "aom", "--yuv", "420", "--speed", "8"]
    assert "--tilecolslog2" in document["encoder_options"]
    assert "均值" in document["description"]


def test_manifest_uses_the_upstream_filename_and_a_runner_alias() -> None:
    videos = manifest_document()["videos"]
    assert videos["BQTerrace"]["filename"] == "BQTerrace_1920x1080_60-dianbo.yuv"
    assert videos["BQTerrace"]["alternate_filenames"] == ["BQTerrace_1920x1080_60.yuv"]
    assert videos["Film2012"]["filename"] == "Film2012_1920x1080_25_8bit_8Mbps.yuv"
    assert videos["messi"]["filename"] == "messi_1920x1080_25_1000.yuv"
    for video in videos.values():
        assert video["alternate_filenames"] != [video["filename"]]


def test_manifest_pins_the_reference_media_digests() -> None:
    videos = manifest_document()["videos"]
    assert videos["BQTerrace"]["sha256"] == (
        "5677e7ef3806d99d899d80157d69a1b875d99b089ce62a781c4f2ac6ea4d07a7"
    )
    assert videos["Film2012"]["sha256"] == (
        "27d9bc94719516e6224efa0a46abbd64c53c610b7a802ef83b045260d006a1fc"
    )
    assert videos["messi"]["sha256"] == (
        "1097fcd4c6590e9affa93be5ed0b679f4d8c1366bdfa29381fa594f54b253c1b"
    )


def _run_with_common(snippet: str, **environment: str) -> subprocess.CompletedProcess:
    """Source scripts/common.sh and run a snippet against it, offline."""
    return subprocess.run(
        ["bash", "--noprofile", "--norc", "-c", f'source "$1"; {snippet}', "bash", str(COMMON)],
        env={**os.environ, "LIBAVIF_BUILD_JOBS": "8", **environment},
        capture_output=True,
        text=True,
        check=False,
    )


def test_media_directories_prefer_the_component_local_archive() -> None:
    text = COMMON.read_text(encoding="utf-8")
    local = text.index('"/home/runner/software/libavif/media"')
    local_video = text.index('"/home/runner/software/libavif/video"')
    legacy = text.index('"/home/runner/software/media/video"')
    material = text.index('"/home/test/Test/video"')
    assert local < local_video < legacy < material


def test_media_resolution_accepts_a_complete_directory(tmp_path: Path) -> None:
    media = tmp_path / "media"
    media.mkdir()
    # BQTerrace is accepted through its alias, the other two by primary name.
    for name in (
        "BQTerrace_1920x1080_60.yuv",
        "Film2012_1920x1080_25_8bit_8Mbps.yuv",
        "messi_1920x1080_25_1000.yuv",
    ):
        (media / name).write_bytes(b"\0")
    result = _run_with_common(
        'rc=0; libavif_resolve_media || rc=$?; printf "rc=%s media=%s\\n" "$rc" "${LIBAVIF_MEDIA_DIR}"',
        LIBAVIF_MEDIA_DIR=str(media),
    )
    assert result.returncode == 0, result.stdout + result.stderr
    assert f"rc=0 media={media}" in result.stdout
    assert "[deps] media directory (LIBAVIF_MEDIA_DIR)" in result.stdout


def test_media_resolution_lists_every_missing_file_and_returns_40(tmp_path: Path) -> None:
    media = tmp_path / "media"
    media.mkdir()
    (media / "BQTerrace_1920x1080_60.yuv").write_bytes(b"\0")
    result = _run_with_common(
        'rc=0; libavif_resolve_media || rc=$?; printf "rc=%s\\n" "$rc"',
        LIBAVIF_MEDIA_DIR=str(media),
    )
    assert result.returncode == 0, result.stdout + result.stderr
    assert "rc=40" in result.stdout
    for name in ("Film2012_1920x1080_25_8bit_8Mbps.yuv", "messi_1920x1080_25_1000.yuv"):
        assert f"[deps] MISSING: {name}" in result.stdout, name
    assert "BQTerrace_1920x1080_60-dianbo.yuv" not in result.stdout
    assert "install -m0644" in result.stdout
    assert "/home/runner/software/libavif/media" in result.stdout
    assert "README.md#素材" in result.stdout


def test_media_resolution_rejects_a_missing_override_directory(tmp_path: Path) -> None:
    result = _run_with_common(
        'rc=0; libavif_resolve_media || rc=$?; printf "rc=%s\\n" "$rc"',
        LIBAVIF_MEDIA_DIR=str(tmp_path / "absent"),
    )
    assert result.returncode == 0, result.stdout + result.stderr
    assert "rc=40" in result.stdout
    assert "LIBAVIF_MEDIA_DIR is not a directory" in result.stdout
    assert "README.md#素材" in result.stdout


# ---------------------------------------------------------------------------
# harness and parser
# ---------------------------------------------------------------------------


def test_harness_imports_only_the_standard_library() -> None:
    text = HARNESS.read_text(encoding="utf-8")
    modules = re.findall(r"^(?:import|from)\s+([a-zA-Z0-9_.]+)", text, re.MULTILINE)
    allowed = {
        "__future__", "argparse", "binascii", "csv", "hashlib", "json", "os", "statistics",
        "struct", "subprocess", "sys", "time", "zlib", "pathlib", "typings", "datetime",
    }
    for module in modules:
        assert module.split(".")[0] in allowed, module


def test_harness_enforces_the_sampling_contract() -> None:
    text = HARNESS.read_text(encoding="utf-8")
    assert "--warmups" in text and "--samples" in text
    assert "args.warmups < 1 or args.samples < 5" in text
    assert "COMPLETE_MARKER" in text
    assert "cpu_pinning" in text and "memory_pinning" in text
    assert '"affinity": "unbound"' in text
    assert '"statistic": "mean"' in text
    assert "statistics.mean(samples)" in text
    assert "alternate_filenames" in text
    assert "mtime_ns" in text
    assert "encoded_sha256" in text and "decoded_yuv_sha256" in text
    # The current reference material no longer compares digests between
    # iterations and does not observe the encoder process tree.
    assert "differs" not in text, "per-iteration digest comparison must be gone"
    assert "traced" not in text, "encoder process-tree observation must be gone"


def load_harness():
    spec = importlib.util.spec_from_file_location("libavif_bench_encode", HARNESS)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def test_harness_resolves_primary_filename_then_alias(tmp_path: Path) -> None:
    harness = load_harness()
    video = {
        "filename": "BQTerrace_1920x1080_60-dianbo.yuv",
        "alternate_filenames": ["BQTerrace_1920x1080_60.yuv"],
    }
    (tmp_path / "BQTerrace_1920x1080_60.yuv").write_bytes(b"x")
    assert harness.resolve_video(tmp_path, "BQTerrace", video).name == "BQTerrace_1920x1080_60.yuv"
    (tmp_path / "BQTerrace_1920x1080_60-dianbo.yuv").write_bytes(b"x")
    assert (
        harness.resolve_video(tmp_path, "BQTerrace", video).name
        == "BQTerrace_1920x1080_60-dianbo.yuv"
    )
    with pytest.raises(ValueError) as error:
        harness.resolve_video(
            tmp_path, "messi", {"filename": "a.yuv", "alternate_filenames": ["b.yuv"]}
        )
    assert "a.yuv" in str(error.value) and "b.yuv" in str(error.value)


def test_harness_rejects_a_yuv_shorter_than_one_frame(tmp_path: Path) -> None:
    harness = load_harness()
    short = tmp_path / "short.yuv"
    short.write_bytes(b"\0" * 16)
    with pytest.raises(ValueError) as error:
        harness.prepare_image(short, tmp_path, "short")
    assert "too short" in str(error.value)


def good_evidence(manifest: dict, values: list[float]) -> dict:
    cases = {}
    for scenario in manifest["scenarios"]:
        cases[scenario["name"]] = {
            "group": scenario["group"],
            "subgroup": scenario["subgroup"],
            "qp": scenario["qp"],
            "samples_ms": list(values),
            "mean_ms": sum(values) / len(values),
            "encoded_sha256": "a" * 64,
            "decoded_yuv_sha256": "b" * 64,
        }
    return {
        "cpus_allowed": 384,
        "cpu_pinning": "none",
        "memory_pinning": "none",
        "affinity": "unbound",
        "native_threads": 8,
        "warmups": 1,
        "samples": len(values),
        "statistic": "mean",
        "source_mode": "unpatched",
        "cases": cases,
    }


def write_inputs(tmp_path: Path, evidence: dict, csv_value: str | None = None) -> tuple[Path, Path]:
    manifest = manifest_document()
    values = evidence["cases"][manifest["scenarios"][0]["name"]]["samples_ms"]
    value = csv_value if csv_value is not None else f"{sum(values) / len(values):.6f}"
    results = tmp_path / "results"
    results.mkdir()
    lines = ["scenario,iterations,ms_per_image,status"]
    for scenario in manifest["scenarios"]:
        lines.append(f"{scenario['name']},{evidence['samples']},{value},OK")
    csv_path = results / "result_bench-libavif.csv"
    csv_path.write_text("\n".join(lines) + "\n", encoding="utf-8")
    evidence_path = results / "evidence.json"
    evidence_path.write_text(json.dumps(evidence), encoding="utf-8")
    return csv_path, evidence_path


def run_parser(
    tmp_path: Path,
    csv_path: Path,
    evidence_path: Path,
    samples: int = SAMPLES,
    source_mode: str = "unpatched",
):
    output = tmp_path / "benchmark_libavif.json"
    result = subprocess.run(
        [
            sys.executable,
            str(PARSER),
            "--csv", str(csv_path),
            "--evidence", str(evidence_path),
            "--manifest", str(MANIFEST),
            "--output", str(output),
            "--warmups", "1",
            "--samples", str(samples),
            "--version", "0.9.3",
            "--architecture", "aarch64",
            "--variant", "base",
            "--source-mode", source_mode,
        ],
        capture_output=True,
        text=True,
        check=False,
    )
    return result, output


def test_parser_records_the_patched_source_mode(tmp_path: Path) -> None:
    manifest = manifest_document()
    evidence = good_evidence(manifest, [150.0, 152.0, 148.0, 151.0, 149.0])
    evidence["source_mode"] = "aarch64-patched"
    csv_path, evidence_path = write_inputs(tmp_path, evidence)
    result, output = run_parser(tmp_path, csv_path, evidence_path, source_mode="aarch64-patched")
    assert result.returncode == 0, result.stderr
    document = json.loads(output.read_text(encoding="utf-8"))
    assert document["parameters"]["source_mode"] == "aarch64-patched"


def test_parser_accepts_a_contract_conforming_run(tmp_path: Path) -> None:
    manifest = manifest_document()
    evidence = good_evidence(manifest, [150.0, 152.0, 148.0, 151.0, 149.0])
    csv_path, evidence_path = write_inputs(tmp_path, evidence)
    result, output = run_parser(tmp_path, csv_path, evidence_path)
    assert result.returncode == 0, result.stderr
    document = json.loads(output.read_text(encoding="utf-8"))
    assert document["software"] == "libavif"
    assert document["version"] == "0.9.3"
    assert document["architecture"] == "aarch64"
    assert document["parameters"]["cpu_pinning"] == "none"
    assert document["parameters"]["statistic"] == "mean"
    assert len(document["results"]) == 6
    for name, item in document["results"].items():
        assert item["value"] == pytest.approx(150.0)
        assert item["mean_ms"] == pytest.approx(150.0)
        assert item["statistic"] == "mean"
        assert item["unit"] == "ms"
        assert item["direction"] == "lower_is_better"
        assert item["group"] == "AV1编码"
        assert len(item["samples"]) == SAMPLES


@pytest.mark.parametrize(
    ("mutate", "message"),
    [
        (lambda item: item["cases"].pop("messi_qp32_c8"), "expected"),
        (lambda item: item.update(cpu_pinning="numactl --membind=3"), "pinning"),
        (lambda item: item.update(memory_pinning="localalloc"), "pinning"),
        (lambda item: item.update(affinity="cpuset"), "affinity"),
        (lambda item: item.update(statistic="p50"), "statistic"),
        (lambda item: item.update(source_mode="aarch64-patched"), "source_mode"),
        (lambda item: item.update(warmups=0), "warm-ups"),
        (lambda item: item.update(native_threads="8"), "thread count"),
        (lambda item: item["cases"]["Film2012_qp20_c8"].update(samples_ms=[1.0]), "expected 5"),
        (lambda item: item["cases"]["Film2012_qp20_c8"].update(encoded_sha256="short"), "sha256"),
        (lambda item: item["cases"]["Film2012_qp20_c8"]["samples_ms"].__setitem__(2, 0.0), "positive"),
    ],
)
def test_parser_rejects_contract_violations(tmp_path: Path, mutate, message: str) -> None:
    manifest = manifest_document()
    evidence = good_evidence(manifest, [150.0, 152.0, 148.0, 151.0, 149.0])
    mutate(evidence)
    csv_path, evidence_path = write_inputs(tmp_path, evidence)
    result, _ = run_parser(tmp_path, csv_path, evidence_path)
    assert result.returncode == 1
    assert message in result.stderr


def test_parser_rejects_a_failed_status_and_a_short_sample_count(tmp_path: Path) -> None:
    manifest = manifest_document()
    evidence = good_evidence(manifest, [150.0, 152.0, 148.0, 151.0, 149.0])
    csv_path, evidence_path = write_inputs(tmp_path, evidence)
    csv_path.write_text(
        csv_path.read_text(encoding="utf-8").replace("Film2012_qp20_c8,5,150.000000,OK",
                                                     "Film2012_qp20_c8,5,,FAIL"),
        encoding="utf-8",
    )
    result, _ = run_parser(tmp_path, csv_path, evidence_path)
    assert result.returncode == 1
    assert "status" in result.stderr


def test_parser_rejects_a_csv_that_disagrees_with_the_samples(tmp_path: Path) -> None:
    manifest = manifest_document()
    evidence = good_evidence(manifest, [150.0, 152.0, 148.0, 151.0, 149.0])
    csv_path, evidence_path = write_inputs(tmp_path, evidence, csv_value="999.000000")
    result, _ = run_parser(tmp_path, csv_path, evidence_path)
    assert result.returncode == 1
    assert "disagrees" in result.stderr


# ---------------------------------------------------------------------------
# standalone entry point
# ---------------------------------------------------------------------------


def test_standalone_help_and_unknown_option(tmp_path: Path) -> None:
    environment = {
        "PATH": "/usr/local/bin:/usr/bin:/bin",
        "PERF_WORK_DIR": str(tmp_path / "work"),
        "RESULTS_DIR": str(tmp_path / "results"),
    }
    help_result = subprocess.run(
        ["bash", str(STANDALONE), "--help"],
        env=environment, capture_output=True, text=True, check=False,
    )
    assert help_result.returncode == 0
    assert "pinning" in help_result.stdout.lower()
    bad = subprocess.run(
        ["bash", str(STANDALONE), "--nope"],
        env=environment, capture_output=True, text=True, check=False,
    )
    assert bad.returncode == 10
