#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/scripts/builders/dispatch.sh"
source "${SCRIPT_DIR}/scripts/stages/start.sh"
source "${SCRIPT_DIR}/scripts/stages/test.sh"
source "${SCRIPT_DIR}/scripts/stages/stop.sh"

standalone_runtime() {
    python3 "${SCRIPT_DIR}/scripts/results/standalone_runtime.py" "$@"
}

cleanup_standalone_workdir() {
    if [[ "${STANDALONE_KEEP_WORK_DIR}" -eq 1 ]]; then
        log_message "keeping standalone work directory: ${PERF_WORK_DIR}"
        return 0
    fi
    if [[ "${STANDALONE_OWNS_WORK_DIR}" -ne 1 ]]; then
        log_message "external work directory was not removed: ${PERF_WORK_DIR}"
        return 0
    fi
    [[ "${PERF_WORK_DIR}" == /home/runner/boostkit-perf/hive/local-* && "${PERF_WORK_DIR}" != '/home/runner/boostkit-perf/hive' ]] || {
        log_error "refusing to clean unexpected work directory: ${PERF_WORK_DIR}"
        return 70
    }
    if [[ -d "${PERF_WORK_DIR}" ]]; then
        rm -rf -- "${PERF_WORK_DIR}" || return 70
    fi
    log_message "cleaned standalone work directory: ${PERF_WORK_DIR}"
}

emergency_standalone_cleanup() {
    set +e
    if [[ "${STANDALONE_STOP_DONE:-0}" -ne 1 ]]; then
        stop_hive_runtime
    fi
    if [[ "${STANDALONE_CLEANUP_DONE:-0}" -ne 1 ]]; then
        cleanup_standalone_workdir
    fi
}

run_hive_standalone() {
    local stage_status=0 failed_stage='' cleanup_status='passed' command_status='passed'

    configure_runtime_paths || return $?
    STANDALONE_STOP_DONE=0
    STANDALONE_CLEANUP_DONE=0
    trap emergency_standalone_cleanup EXIT
    initialize_runtime || return $?
    : > "${RESULTS_DIR}/results.log"

    standalone_runtime system "${RESULTS_DIR}/system_info.json"
    standalone_runtime runtime "${RESULTS_DIR}/runtime_before.json"
    if build_hive; then
        :
    else
        stage_status=$?
        failed_stage='build'
    fi
    if [[ "${stage_status}" -eq 0 ]]; then
        if start_hive_runtime; then
            :
        else
            stage_status=$?
            failed_stage='start'
        fi
    fi
    if [[ "${stage_status}" -eq 0 ]]; then
        if run_hive_benchmarks; then
            :
        else
            stage_status=$?
            failed_stage='test'
        fi
    fi
    stop_hive_runtime || { cleanup_status='failed'; stage_status=70; }
    STANDALONE_STOP_DONE=1
    standalone_runtime runtime "${RESULTS_DIR}/runtime_after.json"
    standalone_runtime build-info "${RESULTS_DIR}/build_info.json" \
        "${SOFTWARE_VERSION}" "${PERF_ACTUAL_VERSION_FILE}" \
        "$(normalize_architecture "${EXPECTED_ARCH}")" "${PERF_RUN_ID}"
    cleanup_standalone_workdir || { cleanup_status='failed'; stage_status=70; }
    STANDALONE_CLEANUP_DONE=1

    [[ "${stage_status}" -eq 0 ]] || command_status='failed'
    standalone_runtime finalize "${RESULTS_DIR}" "${SOFTWARE_VERSION}" \
        "$(normalize_architecture "${EXPECTED_ARCH}")" \
        "${PERF_RUN_ID}" "${command_status}" "${cleanup_status}" "${failed_stage}"
    trap - EXIT
    [[ "${stage_status}" -eq 0 ]] || return "${stage_status}"
    [[ "${cleanup_status}" == "passed" ]] || return 70
    return 0
}

usage() {
    cat <<USAGE
Usage: $(basename "$0") [OPTIONS]

Deploy Apache Hive ${SOFTWARE_VERSION} (with Tez ${TEZ_VERSION}, Hadoop ${HADOOP_VERSION},
ZooKeeper ${ZOOKEEPER_VERSION}, and MariaDB) inside a task-private openEuler 24.03 LTS SP4
container (64 vCPU / 256 GiB, NUMA-pinned), generate TPC-DS SF=${HIVE_SCALE} ORC data,
and execute all 99 TPC-DS queries. The optimized variant is not implemented and fails fast.

Options:
  --version VERSION       Hive version (default: ${SOFTWARE_VERSION})
  --variant VARIANT       base or optimized (default: base)
  --results-dir DIR       Persistent result directory
  --keep-workdir          Keep the isolated work directory for debugging
  -h, --help              Show this help

Environment overrides:
  SOFTWARE_VERSION, EXPECTED_ARCH, PERF_VARIANT, RESULTS_DIR, PERF_WORK_DIR,
  HIVE_OFFLINE_DIR, HIVE_IMAGE_ARCHIVE_DIR, HIVE_PRELOADED_IMAGE,
  HIVE_CONTAINER_CPUS, HIVE_CONTAINER_MEMORY, HIVE_CPUSET, HIVE_MEMSET,
  HIVE_NUMA_NODES, HIVE_SCALE, HIVE_REPLICATION, HIVE_YARN_MEMORY_MB,
  HIVE_TEZ_CONTAINER_MB, HIVE_REDUCERS_MAX
USAGE
}

main() {
    while [[ "$#" -gt 0 ]]; do
        case "$1" in
            --version)
                [[ "$#" -ge 2 ]] || { log_error "--version requires a value"; return 10; }
                SOFTWARE_VERSION="$2"
                shift 2
                ;;
            --variant)
                [[ "$#" -ge 2 ]] || { log_error "--variant requires a value"; return 10; }
                PERF_VARIANT="$2"
                shift 2
                ;;
            --results-dir)
                [[ "$#" -ge 2 ]] || { log_error "--results-dir requires a value"; return 10; }
                RESULTS_DIR="$2"
                shift 2
                ;;
            --keep-workdir)
                STANDALONE_KEEP_WORK_DIR=1
                shift
                ;;
            -h|--help)
                usage
                return 0
                ;;
            *)
                log_error "unsupported option: $1"
                usage
                return 10
                ;;
        esac
    done

    validate_variant || return $?
    configure_runtime_paths || return $?
    mkdir -p "${RESULTS_DIR}" || return $?
    local pipeline_status=0
    set +e
    run_hive_standalone 2>&1 | tee -a "${RESULTS_DIR}/results.log"
    pipeline_status="${PIPESTATUS[0]}"
    set -e
    log_message "standalone results: ${RESULTS_DIR}"
    return "${pipeline_status}"
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    main "$@"
fi
