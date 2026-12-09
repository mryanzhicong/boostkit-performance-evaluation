#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

write_fastdfs_configurations() {
    local tracker_addr tracker_host
    tracker_addr="$(fastdfs_tracker_addr)"
    # FastDFS refuses a loopback tracker_server in storage.conf, so storage
    # registers against the container's non-loopback IPv4 address.
    tracker_host="$(container_exec sh -c "hostname -I | awk '{print \$1}'" | tr -d '\r')"
    if [[ -z "${tracker_host}" ]]; then
        log_message "ERROR: cannot determine the container IP for tracker_server"
        return 40
    fi
    export TRACKER_HOST="${tracker_host}"
    mkdir -p "${CONF_DIR}" "${TRACKER_BASE}" "${STORAGE_BASE}" "${STORAGE_DATA}" "${RUNTIME_DIR}/client" || return 40

    # /etc/fdfs/*.conf are created inside the container by setup.sh during the
    # build stage, so the samples have to be read from there and written into
    # the bind-mounted work directory.
    container_exec env \
        "CONF_DIR=${CONF_DIR}" \
        "TRACKER_BASE=${TRACKER_BASE}" \
        "TRACKER_PORT=${TRACKER_PORT}" \
        "STORAGE_BASE=${STORAGE_BASE}" \
        "STORAGE_DATA=${STORAGE_DATA}" \
        "STORAGE_PORT=${STORAGE_PORT}" \
        "CLIENT_BASE=${RUNTIME_DIR}/client" \
        "TRACKER_ADDR=${tracker_addr}" \
        "STORAGE_TRACKER_ADDR=${tracker_host}:${TRACKER_PORT}" \
        bash -c '
            set -euo pipefail
            sed -e "s|^base_path *=.*|base_path = ${TRACKER_BASE}|" \
                -e "s|^port *=.*|port = ${TRACKER_PORT}|" \
                /etc/fdfs/tracker.conf > "${CONF_DIR}/tracker.conf"
            sed -e "s|^base_path *=.*|base_path = ${STORAGE_BASE}|" \
                -e "s|^store_path0 *=.*|store_path0 = ${STORAGE_DATA}|" \
                -e "s|^port *=.*|port = ${STORAGE_PORT}|" \
                -e "s|^#*tracker_server *=.*|tracker_server = ${STORAGE_TRACKER_ADDR}|" \
                -e "s|^disk_reader_threads *=.*|disk_reader_threads = 1|" \
                -e "s|^disk_writer_threads *=.*|disk_writer_threads = 1|" \
                /etc/fdfs/storage.conf > "${CONF_DIR}/storage.conf"
            sed -e "s|^base_path *=.*|base_path = ${CLIENT_BASE}|" \
                -e "s|^#*tracker_server *=.*|tracker_server = ${TRACKER_ADDR}|" \
                /etc/fdfs/client.conf > "${CONF_DIR}/client.conf"
        ' || {
        log_message "ERROR: failed to generate the FastDFS configs inside the container"
        return 40
    }

    grep -q "tracker_server = ${tracker_host}:${TRACKER_PORT}" "${CONF_DIR}/storage.conf" || {
        log_message "ERROR: failed to point storage.conf at ${tracker_host}:${TRACKER_PORT}"
        return 40
    }
    grep -q "disk_reader_threads = 1" "${CONF_DIR}/storage.conf" || {
        log_message "ERROR: failed to apply the single-disk reader/writer thread settings"
        return 40
    }
}

start_fastdfs_daemons() {
    container_exec fdfs_trackerd "${CONF_DIR}/tracker.conf" start || {
        log_message "ERROR: failed to start fdfs_trackerd"
        return 40
    }
    container_exec fdfs_storaged "${CONF_DIR}/storage.conf" start || {
        log_message "ERROR: failed to start fdfs_storaged"
        return 40
    }
}

wait_for_storage_active() {
    local attempts=60 output
    while (( attempts > 0 )); do
        output="$(container_exec fdfs_monitor "${CONF_DIR}/client.conf" 2>&1 || true)"
        if grep -q "ACTIVE" <<< "${output}"; then
            return 0
        fi
        sleep 2
        ((attempts--))
    done
    log_message "ERROR: storage did not register as ACTIVE within 120s"
    printf '%s\n' "${output}" | tail -n 20
    return 40
}

run_upload_smoke() {
    local output
    output="$(container_exec sh -c '
        printf "Hello FastDFS on openEuler SP4\n" > /tmp/fastdfs_smoke.txt
        fdfs_test "$1" upload /tmp/fastdfs_smoke.txt 2>&1' sh "${CONF_DIR}/client.conf" || true)"
    if ! grep -q "group1/M00" <<< "${output}"; then
        log_message "ERROR: upload smoke test did not return a group1/M00 file id"
        printf '%s\n' "${output}" | tail -n 20
        return 40
    fi
    log_message "upload smoke test returned a group1/M00 file id"
}

start_fastdfs_runtime() {
    initialize_runtime || return $?
    check_fastdfs_container || return $?
    [[ ! -e "${RUNTIME_DIR}" ]] || {
        log_message "ERROR: FastDFS runtime directory is not clean: ${RUNTIME_DIR}"
        return 20
    }
    write_fastdfs_configurations || return $?
    start_fastdfs_daemons || return $?
    wait_for_storage_active || return $?
    run_upload_smoke || return $?
    log_message "FastDFS storage is ACTIVE on tracker 127.0.0.1:${TRACKER_PORT}, storage port ${STORAGE_PORT}"
}
