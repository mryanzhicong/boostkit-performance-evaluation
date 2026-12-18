#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

write_nginx_configuration() {
    local user_directive=""
    mkdir -p "${RUNTIME_DIR}" || return 40
    # When the container itself runs as root (for example a local smoke run as
    # root), nginx would drop its workers to "nobody" and lose access to a
    # private work directory.  Keep workers on the invoking user in that case.
    if [[ "$(container_exec id -u)" == "0" ]]; then
        user_directive="user root;"
    fi
    cat > "${NGINX_CONF}" <<EOF
${user_directive:+${user_directive}
}worker_processes auto;
error_log ${RUNTIME_DIR}/error.log warn;
pid ${RUNTIME_DIR}/nginx.pid;

events {
    worker_connections 10240;
}

http {
    include ${NGINX_INSTALL_DIR}/conf/mime.types;
    default_type text/plain;
    access_log ${RUNTIME_DIR}/access.log;
    sendfile on;
    tcp_nopush on;
    tcp_nodelay on;
    keepalive_timeout 65;

    server {
        listen ${NGINX_PORT};
        server_name localhost;
        root ${DOCROOT_DIR};

        location / {
            try_files \$uri =404;
        }
    }
}
EOF
}

create_benchmark_payloads() {
    container_exec env \
        "DOCROOT=${DOCROOT_DIR}" \
        "SMALL=${NGINX_SMALL_FILE_BYTES}" \
        "LARGE=${NGINX_LARGE_FILE_BYTES}" \
        bash -c '
            set -euo pipefail
            mkdir -p "${DOCROOT}"
            head -c "${SMALL}" /dev/zero | tr '\0' 'x' > "${DOCROOT}/bench_1k.html"
            head -c "${LARGE}" /dev/zero | tr '\0' 'x' > "${DOCROOT}/bench_64k.html"
            actual_small="$(stat -c %s "${DOCROOT}/bench_1k.html")"
            actual_large="$(stat -c %s "${DOCROOT}/bench_64k.html")"
            [[ "${actual_small}" == "${SMALL}" && "${actual_large}" == "${LARGE}" ]] || {
                printf "payload size mismatch: %s/%s\n" "${actual_small}" "${actual_large}" >&2
                exit 1
            }
        ' || {
        log_message "ERROR: failed to create deterministic benchmark payloads"
        return 40
    }
}

start_nginx_process() {
    container_exec "${NGINX_BIN}" -c "${NGINX_CONF}" || {
        log_message "ERROR: failed to start nginx inside the container"
        return 40
    }
}

wait_for_nginx() {
    local scenario file expected actual attempts=30
    for scenario in bench_1k bench_64k; do
        file="$(nginx_scenario_file "${scenario}")" || return 10
        expected="$(nginx_scenario_bytes "${scenario}")" || return 10
        attempts=30
        while (( attempts > 0 )); do
            actual="$(curl --silent --max-time 2 --output /dev/null --write-out '%{http_code} %{size_download}' \
                "$(nginx_url "${file}")" 2>/dev/null || true)"
            if [[ "${actual}" == "200 ${expected}" ]]; then
                break
            fi
            sleep 1
            ((attempts--))
        done
        if (( attempts == 0 )); then
            log_message "ERROR: nginx did not serve ${file} with ${expected} bytes (last: ${actual:-none})"
            return 40
        fi
    done
}

start_nginx_runtime() {
    initialize_runtime || return $?
    check_nginx_container || return $?
    [[ -x "${NGINX_BIN}" ]] || {
        log_message "ERROR: nginx build artifacts are unavailable: ${NGINX_BIN}"
        return 40
    }
    [[ ! -e "${RUNTIME_DIR}" ]] || {
        log_message "ERROR: nginx runtime directory is not clean: ${RUNTIME_DIR}"
        return 20
    }
    write_nginx_configuration || return $?
    create_benchmark_payloads || return $?
    start_nginx_process || return $?
    wait_for_nginx || return $?
    log_message "nginx ${SOFTWARE_VERSION} is serving static payloads on port ${NGINX_PORT} inside ${NGINX_CONTAINER_NAME}"
}
