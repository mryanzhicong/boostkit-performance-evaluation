#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

SUMMARY="${RESULTS_DIR}/summary.csv"
SQL_LOG_DIR="${RESULTS_DIR}/sql-logs"

find_query_dir() {
    container_exec env "TESTBENCH=${HIVE_TESTBENCH_DIR}" bash -c '
        set -euo pipefail
        best=""
        for d in "${TESTBENCH}"/sample-queries-tpcds "${TESTBENCH}"/sample-queries-tpcds-*; do
            [[ -d "${d}" ]] || continue
            count="$(find "${d}" -maxdepth 1 -name "*.sql" | wc -l)"
            if (( count == 99 )); then echo "${d}"; exit 0; fi
            [[ -z "${best}" || ${count} -gt $(find "${best}" -maxdepth 1 -name "*.sql" | wc -l) ]] && best="${d}"
        done
        [[ -n "${best}" ]] && { echo "${best}"; exit 0; }
        exit 1
    '
}

check_database() {
    container_exec env "JAVA_HOME=${JAVA_HOME}" "HADOOP_HOME=${HADOOP_HOME}" \
        "HADOOP_CONF_DIR=${HADOOP_HOME}/etc/hadoop" "HIVE_CONF_DIR=${HIVE_PKG_HOME}/conf" \
        "PATH=${JAVA_HOME}/bin:${HIVE_PKG_HOME}/bin:/usr/bin:/bin" \
        "${HIVE_PKG_HOME}/bin/hive" -e "show databases;" 2>/dev/null | grep -qx "${HIVE_DB_NAME}"
}

run_sql_loop() {
    local query_dir="$1"
    mkdir -p "${SQL_LOG_DIR}" || return 40
    printf 'sql_name,elapsed_ms,return_code\n' > "${SUMMARY}" || return 40
    container_exec env "JAVA_HOME=${JAVA_HOME}" "HADOOP_HOME=${HADOOP_HOME}" \
        "HADOOP_CONF_DIR=${HADOOP_HOME}/etc/hadoop" "HIVE_CONF_DIR=${HIVE_PKG_HOME}/conf" \
        "PATH=${JAVA_HOME}/bin:${HIVE_PKG_HOME}/bin:/usr/bin:/bin" \
        "QUERY_DIR=${query_dir}" "SUMMARY=${SUMMARY}" "LOG_DIR=${SQL_LOG_DIR}" \
        "DB=${HIVE_DB_NAME}" "TEZ_MB=${HIVE_TEZ_CONTAINER_MB}" bash -c '
        set -uo pipefail
        for file in $(ls -v "${QUERY_DIR}"/*.sql); do
            sqlname="$(basename "${file}" .sql)"
            start_ms="$(date +%s%3N)"
            "${HIVE_PKG_HOME}/bin/hive" --database "${DB}" \
                --hiveconf hive.execution.engine=tez \
                --hiveconf hive.cbo.enable=true \
                --hiveconf hive.exec.compress.intermediate=true \
                --hiveconf "hive.tez.container.size=${TEZ_MB}" \
                --hiveconf "tez.am.resource.memory.mb=${TEZ_MB}" \
                --hiveconf "tez.task.resource.memory.mb=${TEZ_MB}" \
                --hiveconf tez.runtime.io.sort.mb=128 \
                --hiveconf tez.am.container.reuse.enabled=true \
                --hiveconf hive.merge.tezfiles=true \
                --hiveconf hive.exec.reducers.max=200 \
                --hiveconf hive.map.aggr=true \
                --hiveconf hive.vectorized.execution.enabled=true \
                --hiveconf hive.auto.convert.join=true \
                --hiveconf hive.auto.convert.join.noconditionaltask=true \
                --hiveconf hive.convert.join.bucket.mapjoin.tez=false \
                --hiveconf hive.cli.tez.session.async=false \
                --hiveconf hive.fetch.task.conversion=none \
                --hiveconf "hive.session.id=${sqlname}" \
                -f "${file}" > /dev/null 2> "${LOG_DIR}/${sqlname}.log"
            rc=$?
            end_ms="$(date +%s%3N)"
            echo "${sqlname},$((end_ms - start_ms)),${rc}" >> "${SUMMARY}"
            echo "[hive] ${sqlname} rc=${rc} elapsed_ms=$((end_ms - start_ms))"
        done
        exit 0
    ' || { log_message "ERROR: the SQL loop failed unexpectedly"; return 40; }
}

run_hive_benchmarks() {
    initialize_runtime || return $?
    check_hive_container || return $?
    local query_dir
    query_dir="$(find_query_dir || true)"
    [[ -n "${query_dir}" ]] || {
        log_message "ERROR: hive-testbench has no sample-queries-tpcds directory"
        return 40
    }
    log_message "using queries from ${query_dir}"
    check_database || {
        log_message "ERROR: database ${HIVE_DB_NAME} is missing; generate the TPC-DS data first"
        return 40
    }
    run_sql_loop "${query_dir}" || return $?
    python3 "${SCRIPT_DIR}/scripts/results/parse_hive.py" \
        --summary "${SUMMARY}" --output "${RESULTS_DIR}/benchmark_hive.json" || {
        log_message "ERROR: failed to build the metrics document"; return 40; }
    log_message "Hive benchmark finished; metrics written to ${RESULTS_DIR}/benchmark_hive.json"
}
