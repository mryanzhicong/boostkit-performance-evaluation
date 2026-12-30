#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"
source "${CASE_DIR}/scripts/database.sh"

start_nebulagraph_runtime() {
    nebulagraph_paths && nebulagraph_running || return $?
    [[ ! -e "${NEBULA_BASELINE}" ]] || { nebulagraph_error 'baseline already exists for this run'; return 40; }
    log_message 'start the three upstream NebulaGraph services' || return 40
    nebulagraph_start_db || return $?
    local password statement ddl setup id
    read -r password < "${PERF_WORK_DIR}/private/password" || return 40
    driver_exec "${PERF_WORK_DIR}/bin/nebula-console" -addr nebula-db -port 9669 -u root -p nebula \
        -e "CHANGE PASSWORD root FROM 'nebula' TO '${password}';" > "${PERF_WORK_DIR}/private/auth-setup.log" 2>&1 || return 40
    if grep -Eq '\[ERROR([[:space:]]|\])' "${PERF_WORK_DIR}/private/auth-setup.log"; then
        nebulagraph_error 'administrator password initialization failed'
        return 40
    fi
    nebulagraph_wait_query 'YIELD 1 AS ready;' 'ready' 60 > "${RESULTS_DIR}/readiness.log" || return $?
    nebulagraph_console 'ADD HOSTS 127.0.0.1:9779;' || return $?
    nebulagraph_docker_port_ready 9779 || return $?
    nebulagraph_wait_query 'SHOW HOSTS;' 'ONLINE' 120 >> "${RESULTS_DIR}/readiness.log" || return $?

    setup="${RESULTS_DIR}/schema.log"
    ddl="$(python3 "${CASE_DIR}/scripts/prepare_import.py" schema "${CONNECTOR}/scripts/importer_template.yaml")" || return 40
    {
        IFS= read -r statement && nebulagraph_console "${statement}" &&
        nebulagraph_wait_query 'SHOW SPACES;' 'snb_sf10' 120 &&
        nebulagraph_wait_query 'USE snb_sf10; SHOW PARTS;' 'Leader' 120 &&
        while IFS= read -r statement; do
            nebulagraph_console "USE snb_sf10; ${statement}" || return $?
        done
    } <<< "${ddl}" > "${setup}" 2>&1 || return 40
    nebulagraph_wait_query 'USE snb_sf10; SHOW TAG INDEXES;' 'idx_tagclass_name' 120 >> "${setup}" || return $?
    # DDL may be visible to Meta before the graph and storage schema caches
    # accept writes. Probe the real path and remove the temporary records.
    local probe
    read -r -d '' probe <<'NGQL' || true
USE snb_sf10;
INSERT VERTEX Person(firstName, lastName, gender, birthday, creationDate, locationIP, browserUsed, email, speaks) VALUES "boostkit-schema-probe":("test", "", "", "1970-01-01", datetime("1970-01-01T00:00:00.000"), "", "", "", "");
INSERT EDGE LIKES_POST(creationDate) VALUES "boostkit-schema-probe"->"boostkit-schema-probe":(datetime("1970-01-01T00:00:00.000"));
DELETE EDGE LIKES_POST "boostkit-schema-probe"->"boostkit-schema-probe";
DELETE VERTEX "boostkit-schema-probe";
YIELD 1 AS schemaReady;
NGQL
    nebulagraph_wait_query "${probe//$'\n'/ }" 'schemaReady' 120 >> "${setup}" || return $?

    nebulagraph_ready_for_load >> "${setup}" || return $?

    log_message 'import official SF10 data with NebulaGraph Importer' || return 40
    mkdir -p -- "${PERF_WORK_DIR}/import-errors/data" || return 40
    local import_status=0
    driver_exec "${PERF_WORK_DIR}/bin/nebula-importer" -config "${PERF_WORK_DIR}/private/import.yaml" \
        > "${PERF_WORK_DIR}/private/import.log" 2>&1 || import_status=$?
    python3 - "${PERF_WORK_DIR}/private/password" "${PERF_WORK_DIR}/private/import.log" "${RESULTS_DIR}/import.log" <<'PY' || return 40
from pathlib import Path
import sys
password, source, result = map(Path, sys.argv[1:])
result.write_bytes(source.read_bytes().replace(password.read_bytes().strip(), b"[REDACTED]"))
PY
    if [[ "${import_status}" != 0 ]] ||
        find "${PERF_WORK_DIR}/import-errors/data" -type f -size +0c -print -quit | grep -q .; then
        nebulagraph_error 'importer wrote failed data; inspect import.log'; return 40
    fi
    nebulagraph_console 'USE snb_sf10; SUBMIT JOB STATS;' > "${RESULTS_DIR}/stats-job.log" || return $?
    id="$(sed -nE 's/^\|[[:space:]]*([0-9]+)[[:space:]]*\|.*/\1/p' "${RESULTS_DIR}/stats-job.log" | head -1)"
    [[ "${id}" =~ ^[0-9]+$ ]] || return 40
    nebulagraph_wait_query "USE snb_sf10; SHOW JOB ${id};" 'FINISHED' 1800 >> "${RESULTS_DIR}/stats-job.log" || return $?
    nebulagraph_baseline_counts "${RESULTS_DIR}/baseline-check.log" || return $?
    nebulagraph_stop_db && nebulagraph_snapshot || return $?
    log_message 'saved indexed SF10 baseline'
}
