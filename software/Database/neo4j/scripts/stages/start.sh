#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"
source "${CASE_DIR}/scripts/database.sh"

start_neo4j_runtime() {
    neo4j_paths && neo4j_running || return $?
    [[ ! -e "${NEO4J_BASELINE}" ]] || { neo4j_error 'baseline already exists for this run'; return 40; }
    neo4j_set_resources 4C16G || return $?
    log_message 'set up the SF10 database and build indexes' || return 40
    db_exec sh -c 'password=$(cat "$1") && exec neo4j-admin set-initial-password "$password"' \
        neo4j "${PERF_WORK_DIR}/private/password" > "${RESULTS_DIR}/auth-setup.log" 2>&1 || return 40
    db_exec neo4j start || return 40
    neo4j_bolt_ready || return $?
    neo4j_cypher < "${CASE_DIR}/scripts/indexes.cypher" 2>&1 | tee "${RESULTS_DIR}/indexes.log" || return 40
    neo4j_check_baseline "${RESULTS_DIR}/baseline-check.log" || return $?
    db_exec neo4j stop || return 40
    log_message 'save the indexed SF10 baseline' || return 40
    neo4j_snapshot || return 40
}
