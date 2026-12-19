#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"
source "${CASE_DIR}/scripts/database.sh"

nebulagraph_run_round() {
    local spec="$1" load_factor="$2" repetition="$3" tcr="$4"
    local name="${spec}-x${load_factor}-r${repetition}" work raw java_opts status=0
    work="${PERF_WORK_DIR}/runs/${name}"
    raw="${RESULTS_DIR}/rounds/${name}"
    [[ ! -e "${work}" && ! -e "${raw}" ]] || return 50
    mkdir -p -- "${work}/results" "${work}/tmp" "${raw}" || return 50
    log_message "restore SF10 for ${name} (TCR=${tcr})" || return 50
    nebulagraph_restore && nebulagraph_set_resources "${spec}" || return $?
    nebulagraph_start_db || return 50
    nebulagraph_ready_for_load > "${raw}/readiness.log" || return 50
    nebulagraph_baseline_counts "${raw}/baseline-check.log" || return $?
    docker inspect --format '{{.HostConfig.CpusetCpus}} {{.HostConfig.CpusetMems}} {{.HostConfig.Memory}} {{.HostConfig.NanoCpus}}' \
        "${NEBULA_DB_ID}" "${NEBULA_DRIVER_ID}" > "${raw}/resources.txt" || return 50
    python3 "${CASE_DIR}/scripts/prepare.py" properties "${CONNECTOR}/driver/interactive-benchmark.properties" \
        "${PERF_WORK_DIR}/driver/src/main/resources/configuration/ldbc/snb/interactive/sf10.properties" \
        "${PERF_WORK_DIR}" "${work}/benchmark.properties" "${name}" "${tcr}" || return 50
    java_opts="-Xmx8G -Duser.language=en -Duser.country=US -Duser.timezone=UTC -Djava.io.tmpdir=${work}/tmp -Xloggc:${raw}/driver-gc.log -XX:+PrintGCDetails -XX:+PrintGCDateStamps"
    log_message "run ${name}: 6000 warmup, 30994 measurement scan budget" || return 50
    docker exec -w "${CONNECTOR}" "${NEBULA_DRIVER_ID}" env \
        "PATH=${NEBULA_JDK}/bin:/usr/bin:/bin" "JAVA_HOME=${NEBULA_JDK}" "JAVA_TOOL_OPTIONS=${java_opts}" \
        timeout --signal=TERM --kill-after=20s 3500s java -cp target/nebula-1.0.0.jar \
        org.ldbcouncil.snb.driver.Client -P "${work}/benchmark.properties" \
        > "${work}/driver.log" 2>&1 || status=$?
    printf '%s\n' "${status}" > "${raw}/exit-code.txt" || return 50
    # Official Driver diagnostics can include configuration values. Publish a redacted log.
    python3 - "${PERF_WORK_DIR}/private/password" "${work}/driver.log" "${raw}/driver.log" <<'PY' || return 50
from pathlib import Path
import sys
secret, source, target = map(Path, sys.argv[1:])
target.write_bytes(source.read_bytes().replace(secret.read_bytes().strip(), b"[REDACTED]"))
PY
    local file
    for file in "${work}"/results/*-results_log.csv "${work}"/results/*-results.json "${work}"/results/*-validation.json; do
        [[ ! -f "${file}" ]] || cp -- "${file}" "${raw}/" || return 50
    done
    nebulagraph_stop_db > "${raw}/nebulagraph-stop.log" 2>&1 || return 50
    mkdir -p "${raw}/nebulagraph-logs" && cp -a -- "${PERF_WORK_DIR}/db-logs/." "${raw}/nebulagraph-logs/" || return 50
    [[ "${status}" == 0 ]] && grep -Fq 'Workload completed successfully' "${raw}/driver.log" || {
        nebulagraph_error "driver did not complete ${name}; see ${raw}/driver.log"; return 50;
    }
    log_message "complete ${name}"
}

run_nebulagraph_benchmarks() {
    local rep load_factor spec tcr driver_layout driver_cpus driver_node
    nebulagraph_paths && nebulagraph_running || return $?
    driver_layout="$(python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); print(d["driver"],d["driver_numa"])' \
        "${RESULTS_DIR}/cpu-layout.json")" || return 50
    read -r driver_cpus driver_node <<< "${driver_layout}"
    docker update --cpuset-cpus "${driver_cpus}" --cpuset-mems "${driver_node}" "${NEBULA_DRIVER_ID}" >/dev/null || return 50
    for rep in 1 2 3; do
        for load_factor in 8 4 2 1; do
            case "${load_factor}" in 8) tcr=0.07 ;; 4) tcr=0.14 ;; 2) tcr=0.28 ;; 1) tcr=0.56 ;; esac
            for spec in 4C16G 16C64G; do
                nebulagraph_run_round "${spec}" "${load_factor}" "${rep}" "${tcr}" || return $?
            done
        done
    done
    python3 "${CASE_DIR}/scripts/results/parse_benchmark.py" "${RESULTS_DIR}/rounds" "${RESULTS_DIR}/benchmark_nebulagraph.json"
}
