"""Contract tests for the gcc variant-aware stage split."""

from __future__ import annotations

import json
import os
import subprocess
import sys
from pathlib import Path

import pytest
import yaml

CASE_DIR = Path(__file__).resolve().parents[1]
PARSER = CASE_DIR / "scripts" / "results" / "parse_benchmark.py"


def test_case_yaml_stages_use_split_scripts() -> None:
    case = yaml.safe_load((CASE_DIR / "case.yaml").read_text(encoding="utf-8"))
    assert case["versions"] == ["14.4.0", "12.5.0", "12.3.1"]
    stages = case["execution"]["stages"]
    assert stages["build"] == {
        "script": "scripts/builders/dispatch.sh",
        "function": "build_gcc",
    }
    assert stages["start"] == {
        "script": "scripts/stages/start.sh",
        "function": "start_gcc_runtime",
    }
    assert stages["test"] == {
        "script": "scripts/stages/test.sh",
        "function": "run_gcc_benchmarks",
    }
    assert stages["stop"] == {
        "script": "scripts/stages/stop.sh",
        "function": "stop_gcc_runtime",
    }
    build_variant = case["outputs"]["build_variant"]
    assert build_variant["path"] == "build_variant.json"
    assert build_variant["stage"] == "build"
    assert build_variant["required"] is True


def test_optimized_builder_pins_the_kunpeng_aarch64_defaults() -> None:
    builder = (CASE_DIR / "scripts" / "builders" / "optimized.sh").read_text(
        encoding="utf-8"
    )
    common = (CASE_DIR / "scripts" / "common.sh").read_text(encoding="utf-8")
    config = (CASE_DIR / "scripts" / "spec-gcc-aarch64.cfg").read_text(encoding="utf-8")
    assert 'GCC_TARGET_ARCH="armv8.2-a"' in builder
    assert 'GCC_TARGET_TUNE="tsv110"' in builder
    assert '"--with-arch=${GCC_TARGET_ARCH}"' in builder
    assert '"--with-tune=${GCC_TARGET_TUNE}"' in builder
    assert "-Q --help=target" in builder
    assert "build_gcc_base" not in builder
    # The openEuler community path is pinned to one commit and probes a
    # community-only AArch64 core name, so a silently unpatched build fails.
    assert 'GCC_COMMUNITY_VERSION="12.3.1"' in builder
    assert (
        'GCC_COMMUNITY_COMMIT="3092a9751c69a50b092ade25f4ac861f25b01a6b"' in builder
    )
    # The tuned aarch64 leg is produced by the SPEC config, not by baking
    # --with-cpu into the compiler, so the shared config stays stock and the
    # compiler build must not carry a target default.
    assert 'GCC_ARCH_TUNE_FLAGS=("--with-cpu' not in builder
    assert "must be built without --with-cpu" in builder
    assert 'GCC_AARCH64_TUNED_CORE="hip12"' in common
    assert 'GCC_AARCH64_TUNED_PART="0xd06"' in common
    assert '"${probe_flag}"' in builder
    assert "gcc_optimized_verify_community_flag()" in builder
    assert 'GCC_SPEC_CFG_FLAGS=("-mcpu=${GCC_AARCH64_TUNED_CORE}")' in builder
    assert '"spec_cfg_flags": words("GCC_OPTIMIZATION_SPEC_CFG_FLAGS")' in builder
    assert "   OPTIMIZE         = -O3" in config
    assert "mcpu" not in config
    assert 'case "${SOFTWARE_VERSION}" in' in builder
    # The community build adapts its target flags to the machine it builds on.
    assert "gcc_optimized_detect_aarch64_target()" in builder
    assert "gcc_optimized_detect_x86_target()" in builder
    assert '"--with-arch=${level}" "--with-tune=${tune}"' in builder
    assert "x86-64-v4" in builder and "x86-64-v3" in builder
    # The tuned builder records its own provenance and the dispatch layer keeps it.
    dispatch = (CASE_DIR / "scripts" / "builders" / "dispatch.sh").read_text(
        encoding="utf-8"
    )
    assert 'if [[ ! -s "${RESULTS_DIR}/build_variant.json" ]]; then' in dispatch


def _run_builder_snippet(script: str, tmp_path: Path, **extra_env: str):
    return subprocess.run(
        ["bash", "-c", script, "bash", str(CASE_DIR / "scripts" / "builders" / "optimized.sh")],
        env={
            **os.environ,
            "PERF_VARIANT": "optimized",
            "PERF_WORK_DIR": str(tmp_path),
            "RESULTS_DIR": str(tmp_path / "results"),
            **extra_env,
        },
        capture_output=True,
        text=True,
        check=False,
    )


def test_optimized_build_rejects_unsupported_arch(tmp_path: Path) -> None:
    result = _run_builder_snippet(
        'source "$1"; initialize_runtime() { :; }; install_dependencies() { :; }; '
        'EXPECTED_ARCH=riscv64; SOFTWARE_VERSION=12.3.1; build_gcc_optimized',
        tmp_path,
    )
    assert result.returncode == 30
    assert "unsupported architecture" in result.stdout
    assert not (tmp_path / "gcc-src").exists()


def test_aarch64_target_compiles_spec_for_the_kunpeng_950_core(
    tmp_path: Path,
) -> None:
    cpuinfo = tmp_path / "cpuinfo-aarch64"
    cpuinfo.write_text(
        "processor\t: 0\n"
        "CPU implementer\t: 0x48\n"
        "CPU architecture: 8\n"
        "CPU part\t: 0xd06\n"
        "CPU variant\t: 0x0\n",
        encoding="utf-8",
    )
    result = _run_builder_snippet(
        'source "$1"; EXPECTED_ARCH=aarch64; '
        'gcc_optimized_detect_target && '
        'printf "configure=%s\\nspec=%s\\nmarker=%s\\n" '
        '"${#GCC_ARCH_TUNE_FLAGS[@]}" "${GCC_SPEC_CFG_FLAGS[*]}" "${GCC_TUNED_MARKER}"',
        tmp_path,
        GCC_CPUINFO_FILE=str(cpuinfo),
    )
    assert result.returncode == 0, result.stdout + result.stderr
    assert "configure=0" in result.stdout
    assert "spec=-mcpu=hip12" in result.stdout
    assert "marker=hip12" in result.stdout


def test_aarch64_target_rejects_a_part_the_spec_flag_cannot_run_on(
    tmp_path: Path,
) -> None:
    cpuinfo = tmp_path / "cpuinfo-tsv110"
    cpuinfo.write_text(
        "CPU implementer\t: 0x48\nCPU part\t: 0xd01\n", encoding="utf-8"
    )
    result = _run_builder_snippet(
        'source "$1"; EXPECTED_ARCH=aarch64; gcc_optimized_detect_target',
        tmp_path,
        GCC_CPUINFO_FILE=str(cpuinfo),
    )
    assert result.returncode == 30
    assert "requires CPU part 0xd06" in result.stdout


def test_aarch64_target_rejects_an_unknown_cpu_part(tmp_path: Path) -> None:
    cpuinfo = tmp_path / "cpuinfo-unknown"
    cpuinfo.write_text("CPU implementer\t: 0x99\nCPU part\t: 0x1234\n", encoding="utf-8")
    result = _run_builder_snippet(
        'source "$1"; EXPECTED_ARCH=aarch64; gcc_optimized_detect_target',
        tmp_path,
        GCC_CPUINFO_FILE=str(cpuinfo),
    )
    assert result.returncode == 30
    assert "requires CPU part 0xd06" in result.stdout


def test_x86_target_uses_the_host_baseline(tmp_path: Path) -> None:
    cpuinfo = tmp_path / "cpuinfo-x86"
    cpuinfo.write_text(
        "vendor_id\t: GenuineIntel\n"
        "model name\t: Intel(R) Xeon(R) Gold 6248 CPU @ 2.50GHz\n"
        "flags\t\t: fpu vme de sse4_2 avx avx2 avx512f avx512dq\n",
        encoding="utf-8",
    )
    result = _run_builder_snippet(
        'source "$1"; EXPECTED_ARCH=x86_64; '
        'gcc_optimized_detect_target && printf "flags=%s\\nspec=%s\\n" '
        '"${GCC_ARCH_TUNE_FLAGS[*]}" "${#GCC_SPEC_CFG_FLAGS[@]}"',
        tmp_path,
        GCC_CPUINFO_FILE=str(cpuinfo),
    )
    assert result.returncode == 0, result.stdout + result.stderr
    assert "--with-arch=x86-64-v4" in result.stdout
    assert "--with-tune=" in result.stdout
    assert "spec=0" in result.stdout


def test_standalone_variant_option_rejects_unknown_values() -> None:
    result = subprocess.run(
        ["bash", str(CASE_DIR / "gcc_test.sh"), "--variant", "invalid"],
        capture_output=True,
        text=True,
        check=False,
    )
    assert result.returncode == 10
    assert "invalid build variant" in result.stdout


@pytest.mark.parametrize(
    "version,architecture,config_name,variant,expected_flags",
    [
        ("14.4.0", "x86_64", "spec-gcc-x86.cfg", "base", ""),
        ("12.5.0", "aarch64", "spec-gcc-aarch64.cfg", "base", ""),
        ("14.4.0", "aarch64", "spec-gcc-aarch64.cfg", "optimized", ""),
        ("12.3.1", "aarch64", "spec-gcc-aarch64.cfg", "optimized", "-mcpu=hip12"),
        ("12.3.1", "x86_64", "spec-gcc-x86.cfg", "optimized", ""),
    ],
)
def test_spec_configuration_applies_only_the_selected_tuning(
    tmp_path: Path,
    version: str,
    architecture: str,
    config_name: str,
    variant: str,
    expected_flags: str,
) -> None:
    work_dir = tmp_path / architecture
    config_dir = work_dir / "cpu2017" / "config"
    result_dir = work_dir / "results"
    config_dir.mkdir(parents=True)
    result_dir.mkdir()
    compiler_dir = work_dir / "gcc-install"
    output_config = config_dir / config_name
    command = (
        'source "$1"; SOFTWARE_VERSION="$2"; INSTALL_DIR="$3"; '
        'SPEC_DIR="$4"; SPEC_CONFIG_NAME="$5"; SPEC_CONFIG_PATH="$6"; '
        'RESULTS_DIR="$7"; EXPECTED_ARCH="$8"; '
        'prepare_spec_configuration; printf "%s" "$SPEC_RESULT_DIR"'
    )
    result = subprocess.run(
        [
            "bash", "-c", command, "bash",
            str(CASE_DIR / "scripts/stages/test.sh"), version,
            str(compiler_dir), str(config_dir.parent), config_name,
            str(output_config), str(result_dir), architecture,
        ],
        env={**os.environ, "PERF_VARIANT": variant},
        capture_output=True,
        text=True,
        check=False,
    )
    assert result.returncode == 0, result.stderr or result.stdout
    assert result.stdout.splitlines()[-1] == str(
        config_dir.parent / "result" / "gnu" / f"{version}-base" / "result"
    )
    rendered = output_config.read_text(encoding="utf-8")
    assert f"%   define label {version}-base" in rendered
    assert f"%   define  gcc_dir        {compiler_dir}" in rendered
    optimize_line = "   OPTIMIZE         = -O3"
    if expected_flags:
        optimize_line += f" {expected_flags}"
    assert [line for line in rendered.splitlines() if line.startswith("   OPTIMIZE")] == [
        optimize_line
    ]
    assert (result_dir / config_name).read_text(encoding="utf-8") == rendered


@pytest.mark.parametrize("version", ["14.4.0", "12.5.0"])
def test_normalized_parameters_align_across_architectures(tmp_path: Path, version: str) -> None:
    parameters = []
    for architecture in ("x86_64", "aarch64"):
        result_directory = tmp_path / f"spec-results-{architecture}"
        result_directory.mkdir()
        (result_directory / "intrate.001-01.txt").write_text(
            "Est. SPECrate2017_int_base      123.4\n",
            encoding="utf-8",
        )
        output = tmp_path / f"benchmark_gcc-{architecture}.json"
        result = subprocess.run(
            [
                sys.executable,
                str(PARSER),
                str(result_directory),
                str(output),
            ],
            env={
                **os.environ,
                "SOFTWARE_VERSION": version,
                "EXPECTED_ARCH": architecture,
                "PERF_VARIANT": "base",
                "GCC_VERSION_STRING": f"gcc (GCC) {version}",
                "SPEC_CONFIG_NAME": f"spec-gcc-{'x86' if architecture == 'x86_64' else 'aarch64'}.cfg",
                "SPEC_COPIES": "384",
            },
            capture_output=True,
            text=True,
            check=False,
        )
        assert result.returncode == 0, result.stderr
        normalized = json.loads(output.read_text(encoding="utf-8"))
        assert normalized["variant"] == "base"
        assert normalized["results"]["SPECrate2017_int_base"]["value"] == 123.4
        parameters.append(normalized["parameters"])
    assert parameters[0] == parameters[1]
    assert not any("boostkit-perf" in json.dumps(parameter) for parameter in parameters)
