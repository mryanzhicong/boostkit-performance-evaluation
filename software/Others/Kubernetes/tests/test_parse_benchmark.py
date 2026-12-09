"""UnixBench parser regression tests, including the k3s reference-pod copy identity."""

from importlib.util import module_from_spec, spec_from_file_location
from pathlib import Path

import pytest


PARSER = Path(__file__).resolve().parents[1] / "scripts/results/parse_benchmark.py"
SPEC = spec_from_file_location("unixbench_parser", PARSER)
assert SPEC and SPEC.loader
MODULE = module_from_spec(SPEC)
SPEC.loader.exec_module(MODULE)


def report(cpus: int = 32, missing: str = "", partial: bool = False) -> str:
    parts = ["BYTE UNIX Benchmarks (Version 6.0.1)"]
    for copies in (1, cpus):
        parts.extend([
            "Benchmark Run: Mon Nov 02 2026 10:00:00 - 12:00:00",
            f"{cpus} CPUs in system; running {copies} parallel "
            + ("copy" if copies == 1 else "copies") + " of tests",
        ])
        for label in MODULE.TESTS:
            if label != missing:
                samples = 7 if label in {
                    "Dhrystone 2 using register variables", "Double-Precision Whetstone",
                    "Pipe Throughput", "Pipe-based Context Switching", "System Call Overhead",
                } else 2
                parts.append(f"{label:<40} 1000.0 lps   (10.0 s, {samples} samples)")
        parts.append("System Benchmarks Partial Index" if partial else "System Benchmarks Index Values")
        for label in MODULE.TESTS:
            if label != missing:
                parts.append(f"{label:<40} 100.0 1000.0 10.0")
        parts.append("System Benchmarks Index Score                         10.0")
    return "\n".join(parts)


def test_complete_report_has_twenty_six_index_metrics() -> None:
    parsed = MODULE.parse_report(report(), "6.0.1", "x86_64")
    assert len(parsed["results"]) == 26
    assert not any(name.endswith("/result") for name in parsed["results"])
    assert len([name for name in parsed["results"] if name.startswith("1 copy/")]) == 13
    assert parsed["runtime_context"]["copy_counts"] == [1, 32]
    assert "32 copies/System Benchmarks Index Score" in parsed["results"]
    assert parsed["parameters"]["execution_environment"] == "kubernetes"
    assert parsed["parameters"]["container_runtime"] == "k3s v1.32.13+k3s1"
    assert parsed["parameters"]["container_vcpus"] == 32
    assert parsed["parameters"]["container_memory_gib"] == 64
    assert parsed["parameters"]["huge_page_size_kb"] == 0
    assert parsed["parameters"]["cpu_pinning"] == "exclusive-cores-single-numa-node"


def test_real_upstream_row_layout() -> None:
    line = "Dhrystone 2 using register variables       51763945.4 lps   (10.0 s, 10 samples)"
    match = MODULE.RAW.match(line)
    assert match and match.group(1) == "Dhrystone 2 using register variables"
    assert match.group(2) == "51763945.4"


def test_different_cpu_counts_change_metric_identity_not_parameters() -> None:
    x86 = MODULE.parse_report(report(16), "6.0.1", "x86_64", expected_copies=16)
    arm = MODULE.parse_report(report(32), "6.0.1", "aarch64")
    assert x86["parameters"] == arm["parameters"]
    assert set(x86["results"]) & set(arm["results"]) == {
        name for name in x86["results"] if name.startswith("1 copy/")
    }


def test_reference_pod_copy_count_is_enforced() -> None:
    with pytest.raises(ValueError):
        MODULE.parse_report(report(16), "6.0.1", "x86_64")


@pytest.mark.parametrize("content", [report(missing="Pipe Throughput"), report(partial=True)])
def test_incomplete_index_fails(content: str) -> None:
    with pytest.raises(ValueError):
        MODULE.parse_report(content, "6.0.1", "x86_64")


def test_build_and_test_run_inside_a_k3s_pod() -> None:
    case_dir = Path(__file__).resolve().parents[1]
    common = (case_dir / "scripts/common.sh").read_text(encoding="utf-8")
    build = (case_dir / "scripts/builders/base.sh").read_text(encoding="utf-8")
    start = (case_dir / "scripts/stages/start.sh").read_text(encoding="utf-8")
    test = (case_dir / "scripts/stages/test.sh").read_text(encoding="utf-8")
    stop = (case_dir / "scripts/stages/stop.sh").read_text(encoding="utf-8")
    assert "virsh" not in common and "libvirt" not in common
    assert "docker_cmd" not in common
    assert "docker run" not in common and "docker exec" not in common and "docker load" not in common
    assert "k3s_ctr -n k8s.io images import" in common
    assert "start_unixbench_pod" in build and "start_unixbench_pod" in common
    assert "verify_unixbench_pod_os" in build
    assert "install_unixbench_pod_packages" in build
    assert "pod_exec tar -xzf" in build
    assert "pod_exec make -C" in build
    assert "capture_unixbench_pod_environment" in build
    assert "start_unixbench_runtime" in start and "check_unixbench_pod" in start
    assert "run_unixbench_benchmarks" in test
    assert "pod_exec_shell" in test and "./Run" in test
    assert "parse_benchmark.py" in test
    assert "stop_unixbench_pod" in stop and "stop_unixbench_pod" in common


def test_private_k3s_cluster_uses_the_reference_parameters() -> None:
    case_dir = Path(__file__).resolve().parents[1]
    common = (case_dir / "scripts/common.sh").read_text(encoding="utf-8")
    assert "v1.32.13+k3s1" in common
    assert "4aaf9825a92dc885856baab578f18e1881e8d381d42578bcbdabd5d7b7285865" in common
    assert "66b5f9991fe6973169b3eb6e2200022474bb7242d702ada825fa467991717d3a" in common
    assert "--data-dir" in common and "--write-kubeconfig" in common
    assert "--node-name" in common
    assert "--disable traefik,servicelb,metrics-server,local-storage,coredns" in common
    assert "--flannel-backend=none" in common
    assert "--disable-network-policy" in common
    assert "--disable-kube-proxy" in common
    assert "--kubelet-arg=cpu-manager-policy=static" in common
    assert "--kubelet-arg=topology-manager-policy=single-numa-node" in common
    assert "--kubelet-arg=topology-manager-scope=pod" in common
    assert "--kubelet-arg=reserved-cpus=0-1" in common
    assert "--kubelet-arg=fail-swap-on=false" in common
    assert "get --raw /readyz" in common
    assert "seq 1 60" in common and "sleep 5" in common


def test_pod_manifest_requests_guaranteed_exclusive_resources() -> None:
    case_dir = Path(__file__).resolve().parents[1]
    common = (case_dir / "scripts/common.sh").read_text(encoding="utf-8")
    assert "hostNetwork: true" in common
    assert "dnsPolicy: Default" in common
    assert "imagePullPolicy: Never" in common
    assert 'command: ["sleep", "infinity"]' in common
    assert "requests:" in common and "limits:" in common
    assert 'cpu: "${UNIXBENCH_VCPUS}"' in common
    assert 'memory: "${UNIXBENCH_MEMORY_GIB}Gi"' in common
    assert "nodeName: ${UNIXBENCH_K3S_NODE_NAME}" in common
    assert "tolerations:" in common
    assert "kubectl wait --for=condition=Ready" in common or "wait --for=condition=Ready" in common
    assert "describe pod" in common
    # pod names must be RFC 1123 subdomains; the x86_64 architecture and run IDs
    # are not valid verbatim.
    assert "sanitize_k8s_name()" in common
    assert 'UNIXBENCH_POD_NAME="boostkit-unixbench-$(sanitize_k8s_name' in common


def test_pause_sandbox_image_is_cached_before_creating_the_pod() -> None:
    case_dir = Path(__file__).resolve().parents[1]
    common = (case_dir / "scripts/common.sh").read_text(encoding="utf-8")
    assert "rancher/mirrored-pause:3.6" in common
    assert "pause-3.6.tar" in common
    assert "prepare_unixbench_pause_image" in common
    assert "images pull" in common
    start = (case_dir / "scripts/builders/base.sh").read_text(encoding="utf-8")
    assert "start_unixbench_pod" in start


def test_evidence_captures_k3s_node_and_pod_cgroup_limits() -> None:
    case_dir = Path(__file__).resolve().parents[1]
    common = (case_dir / "scripts/common.sh").read_text(encoding="utf-8")
    assert "capture_unixbench_pod_environment()" in common
    assert "k3s version" in common and "kubectl version" in common
    assert "node capacity" in common and "node allocatable" in common
    assert "pod yaml" in common
    assert "pod_cgroup_dir" in common
    assert "pod_container_id" in common
    assert "write_unixbench_cpuinfo_view" in common
    assert "cpuset.cpus" in common and "memory.limit_in_bytes" in common
    assert "pod /proc/self/cgroup" in common
    assert "cgroup directory not found" in common
    assert "container os-release" not in common
    assert "pod os-release" in common


def test_exec_and_cleanup_match_the_pod_contract() -> None:
    case_dir = Path(__file__).resolve().parents[1]
    common = (case_dir / "scripts/common.sh").read_text(encoding="utf-8")
    assert "k3s_kubectl exec" in common
    assert "container_chown_host_paths()" in common
    assert "k3s_kubectl delete pod" in common
    assert "kill -TERM" in common
    assert 'rm -rf "${UNIXBENCH_K3S_DIR}"' in common
    assert "k3s_kubectl delete pod" in common


def test_overrides_allow_small_local_smoke() -> None:
    case_dir = Path(__file__).resolve().parents[1]
    common = (case_dir / "scripts/common.sh").read_text(encoding="utf-8")
    for knob in (
        "UNIXBENCH_VCPUS",
        "UNIXBENCH_MEMORY_BYTES",
        "UNIXBENCH_K3S_BIN",
        "UNIXBENCH_K3S_VERSION",
        "UNIXBENCH_KUBELET_ARGS",
        "UNIXBENCH_POD_MANIFEST_DIR",
    ):
        assert knob in common


def test_optimized_variant_still_fails_explicitly() -> None:
    case_dir = Path(__file__).resolve().parents[1]
    optimized = (case_dir / "scripts/builders/optimized.sh").read_text(encoding="utf-8")
    assert "not implemented" in optimized
    assert "build_unixbench_optimized" in optimized


def test_case_identity_is_the_kubernetes_runtime_name() -> None:
    case_dir = Path(__file__).resolve().parents[1]
    repo = case_dir.parents[2]
    name = "Kubernetes"
    assert case_dir.name == name
    assert (case_dir / "case.yaml").read_text(encoding="utf-8").splitlines()[0] == f"name: {name}"
    assert (case_dir / "README.md").read_text(encoding="utf-8").splitlines()[0].startswith(f"# {name} ")
    registry = (repo / "config/categories.yaml").read_text(encoding="utf-8")
    assert any(line.strip() == f"- {name}" for line in registry.splitlines())
    for workflow in (
        "performance-test.yml",
        "performance-test-blue.yml",
        "development-performance-test.yml",
        "compare-existing-results.yml",
    ):
        text = (repo / ".github/workflows" / workflow).read_text(encoding="utf-8")
        assert any(line.strip() == f"- {name}" for line in text.splitlines())
    parser = (case_dir / "scripts/results/parse_benchmark.py").read_text(encoding="utf-8")
    assert f'"software": "{name}"' in parser
    readme = (case_dir / "README.md").read_text(encoding="utf-8")
    assert "Kubernetes_test.sh" in readme
    assert "Docker_test.sh" not in readme
    assert "k3s" in readme
