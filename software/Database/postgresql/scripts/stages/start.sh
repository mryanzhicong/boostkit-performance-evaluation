#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

start_postgresql_instance() {
    check_postgresql_container || return $?
    if server_exec "${PG_ISREADY_BIN}" -h "${PG_HOST}" -p "${PG_PORT}" -q >/dev/null 2>&1; then
        log_message "ERROR: PostgreSQL is already reachable on the task port ${PG_HOST}:${PG_PORT}"
        log_message 'ERROR: refusing to benchmark a pre-existing service'
        return 20
    fi

    prepare_server_identity || return $?
    log_message "initializing PostgreSQL instance ${PG_INSTANCE_ID} under ${SERVICE_DIR}"
    rm -rf -- "${PGDATA}" "${PG_TMP_DIR}"
    mkdir -p "${PGDATA}" "${PG_TMP_DIR}"
    chown -R "${PG_SERVER_UID}:${PG_SERVER_GID}" "${SERVICE_DIR}" || return 40

    server_exec "${INITDB_BIN}" \
        -D "${PGDATA}" \
        -U "${PG_SUPERUSER}" \
        --auth-local=trust --auth-host=trust \
        --encoding=UTF8 --locale=C --no-sync > "${RESULTS_DIR}/initdb.log" 2>&1 || {
        log_message "ERROR: initdb failed (see ${RESULTS_DIR}/initdb.log)"
        return 40
    }

    launch_postgresql_server prepare || return $?

    if ! server_exec "${PSQL_BIN}" -h "${PG_HOST}" -p "${PG_PORT}" -U "${PG_SUPERUSER}" -d postgres \
        -At -c 'SELECT 1' >/dev/null 2>&1; then
        log_message 'ERROR: PostgreSQL superuser is not reachable over TCP'
        return 40
    fi
    server_exec "${PSQL_BIN}" -h "${PG_HOST}" -p "${PG_PORT}" -U "${PG_SUPERUSER}" -d postgres \
        -c "CREATE DATABASE ${PG_DATABASE}" >> "${RESULTS_DIR}/initdb.log" 2>&1 || {
        log_message "ERROR: cannot create the benchmark database ${PG_DATABASE}"
        return 40
    }
    log_message "PostgreSQL instance ${PG_INSTANCE_ID} is ready for data preparation"
}

start_postgresql_service() {
    local instance_id
    initialize_runtime || return $?
    if [[ ! -x "${POSTGRES_BIN}" || ! -x "${INITDB_BIN}" || ! -x "${PG_ISREADY_BIN}" ]]; then
        log_message 'ERROR: PostgreSQL is not built (run build first)'
        return 40
    fi
    for ((instance_id = 1; instance_id <= PG_INSTANCE_COUNT; instance_id++)); do
        configure_pg_instance "${instance_id}" || return $?
        mkdir -p "${SERVICE_DIR}" "${PG_TMP_DIR}"
        start_postgresql_instance || return $?
    done
    configure_pg_instance 1
}
