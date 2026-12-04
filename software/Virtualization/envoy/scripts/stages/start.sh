#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

write_runtime_configurations() {
    mkdir -p "${RUNTIME_DIR}" || return 40
    set_envoy_runtime_ports || return 40
    printf 'ENVOY_BACKEND_PORT=%s\nENVOY_BACKEND_ADMIN_PORT=%s\nENVOY_DIRECT_PORT=%s\nENVOY_DIRECT_ADMIN_PORT=%s\nENVOY_PROXY_PORT=%s\nENVOY_PROXY_ADMIN_PORT=%s\n' \
        "${ENVOY_BACKEND_PORT}" "${ENVOY_BACKEND_ADMIN_PORT}" \
        "${ENVOY_DIRECT_PORT}" "${ENVOY_DIRECT_ADMIN_PORT}" \
        "${ENVOY_PROXY_PORT}" "${ENVOY_PROXY_ADMIN_PORT}" \
        > "${RUNTIME_DIR}/ports.env" || return 40
    openssl req -x509 -newkey rsa:2048 -nodes -days 1 \
        -keyout "${RUNTIME_DIR}/tls.key" -out "${RUNTIME_DIR}/tls.crt" \
        -subj '/CN=localhost' >/dev/null 2>&1 || return 40

    cat > "${RUNTIME_DIR}/backend.yaml" <<EOF
static_resources:
  listeners:
  - name: backend
    address:
      socket_address: { address: 127.0.0.1, port_value: ${ENVOY_BACKEND_PORT} }
    filter_chains:
    - filters:
      - name: envoy.filters.network.http_connection_manager
        typed_config:
          "@type": type.googleapis.com/envoy.extensions.filters.network.http_connection_manager.v3.HttpConnectionManager
          stat_prefix: backend
          route_config:
            name: backend_route
            virtual_hosts:
            - name: backend
              domains: ["*"]
              routes:
              - match: { prefix: "/" }
                direct_response: { status: 200, body: { inline_string: "ok" } }
          http_filters:
          - name: envoy.filters.http.router
            typed_config:
              "@type": type.googleapis.com/envoy.extensions.filters.http.router.v3.Router
admin:
  access_log_path: /dev/null
  address:
    socket_address: { address: 127.0.0.1, port_value: ${ENVOY_BACKEND_ADMIN_PORT} }
EOF
    cat > "${RUNTIME_DIR}/direct.yaml" <<EOF
static_resources:
  listeners:
  - name: direct_tls
    address:
      socket_address: { address: 127.0.0.1, port_value: ${ENVOY_DIRECT_PORT} }
    filter_chains:
    - transport_socket:
        name: envoy.transport_sockets.tls
        typed_config:
          "@type": type.googleapis.com/envoy.extensions.transport_sockets.tls.v3.DownstreamTlsContext
          common_tls_context:
            tls_certificates:
            - certificate_chain: { filename: "${RUNTIME_DIR}/tls.crt" }
              private_key: { filename: "${RUNTIME_DIR}/tls.key" }
      filters:
      - name: envoy.filters.network.http_connection_manager
        typed_config:
          "@type": type.googleapis.com/envoy.extensions.filters.network.http_connection_manager.v3.HttpConnectionManager
          stat_prefix: direct
          route_config:
            name: direct_route
            virtual_hosts:
            - name: direct
              domains: ["*"]
              routes:
              - match: { prefix: "/" }
                direct_response: { status: 200, body: { inline_string: "ok" } }
          http_filters:
          - name: envoy.filters.http.router
            typed_config:
              "@type": type.googleapis.com/envoy.extensions.filters.http.router.v3.Router
admin:
  access_log_path: /dev/null
  address:
    socket_address: { address: 127.0.0.1, port_value: ${ENVOY_DIRECT_ADMIN_PORT} }
EOF
    cat > "${RUNTIME_DIR}/proxy.yaml" <<EOF
static_resources:
  listeners:
  - name: proxy_tls
    address:
      socket_address: { address: 127.0.0.1, port_value: ${ENVOY_PROXY_PORT} }
    filter_chains:
    - transport_socket:
        name: envoy.transport_sockets.tls
        typed_config:
          "@type": type.googleapis.com/envoy.extensions.transport_sockets.tls.v3.DownstreamTlsContext
          common_tls_context:
            tls_certificates:
            - certificate_chain: { filename: "${RUNTIME_DIR}/tls.crt" }
              private_key: { filename: "${RUNTIME_DIR}/tls.key" }
      filters:
      - name: envoy.filters.network.http_connection_manager
        typed_config:
          "@type": type.googleapis.com/envoy.extensions.filters.network.http_connection_manager.v3.HttpConnectionManager
          stat_prefix: proxy
          route_config:
            name: proxy_route
            virtual_hosts:
            - name: proxy
              domains: ["*"]
              routes:
              - match: { prefix: "/" }
                route: { cluster: local_backend }
          http_filters:
          - name: envoy.filters.http.router
            typed_config:
              "@type": type.googleapis.com/envoy.extensions.filters.http.router.v3.Router
  clusters:
  - name: local_backend
    type: STATIC
    connect_timeout: 1s
    load_assignment:
      cluster_name: local_backend
      endpoints:
      - lb_endpoints:
        - endpoint:
            address:
              socket_address: { address: 127.0.0.1, port_value: ${ENVOY_BACKEND_PORT} }
admin:
  access_log_path: /dev/null
  address:
    socket_address: { address: 127.0.0.1, port_value: ${ENVOY_PROXY_ADMIN_PORT} }
EOF
    if [[ "${PERF_VARIANT}" == optimized ]]; then
        cat > "${RUNTIME_DIR}/kae-openssl.cnf" <<EOF
openssl_conf=openssl_def
[openssl_def]
engines=engine_section
[engine_section]
kae=kae_section
[kae_section]
engine_id=kae
dynamic_path=/usr/local/lib/engines-3.0/kae.so
KAE_CMD_ENABLE_ASYNC=1
default_algorithms=ALL
init=1
EOF
    fi
}

start_envoy_container() {
    local dnf_options=()
    if envoy_container_is_running; then
        log_message "reusing the Envoy container created by the build stage: ${ENVOY_CONTAINER_NAME}"
    else
        create_envoy_container || return $?
    fi
    if [[ -n "${PERF_PROXY:-}" ]]; then
        dnf_options+=("--setopt=proxy=${PERF_PROXY}")
    fi
    log_message "installing Envoy/k6 runtime dependencies inside the private container"
    docker exec --user 0 "${ENVOY_CONTAINER_NAME}" \
        dnf "${dnf_options[@]}" install -y python3 bash libstdc++ procps-ng || return 30
}

start_envoy_process() {
    local name="$1" configuration="$2"
    local container_user
    local -a env_args=(--env "TMPDIR=${TMPDIR}")
    container_user="$(envoy_container_user)" || return $?
    if [[ "${PERF_VARIANT}" == optimized ]]; then
        # The KAE engine and its UADK dependencies live in the task work dir so
        # the container needs no host libraries; OPENSSL_CONF makes OpenSSL load
        # the engine as the default implementation for the algorithms it
        # supports.
        env_args+=(
            --env "OPENSSL_CONF=${RUNTIME_DIR}/kae-openssl.cnf"
            --env "OPENSSL_ENGINES=/usr/local/lib/engines-3.0"
            --env "LD_LIBRARY_PATH=/usr/local/lib:/usr/lib64"
        )
    fi
    docker exec -d --user "${container_user}" "${env_args[@]}" "${ENVOY_CONTAINER_NAME}" \
        bash -c "exec '${ENVOY_BIN}' --config-path '${configuration}' --disable-hot-restart > '${RUNTIME_DIR}/${name}.log' 2>&1" || {
        log_message "ERROR: failed to start the ${name} Envoy process inside the container"
        return 40
    }
}

# A failed engine load silently falls back to software crypto, which would
# publish software numbers as "optimized".  Assert that every Envoy process
# actually mapped kae.so before the benchmark is allowed to start.
verify_kae_loaded_in_envoy() {
    local report

    report="$(docker exec --user 0 "${ENVOY_CONTAINER_NAME}" bash -c '
        pids=$(ps -eo pid,args | awk "/envoy --config-path/ && !/awk/ {print $1}")
        if [ -z "$pids" ]; then
            echo NO_ENVOY_PROCESS
            exit 0
        fi
        for pid in $pids; do
            if grep -q "kae\.so" "/proc/$pid/maps" 2>/dev/null; then
                echo "loaded:$pid"
            else
                echo "missing:$pid"
            fi
        done
    ' 2>&1)" || {
        log_message "ERROR: could not inspect the Envoy processes for the KAE engine"
        return 40
    }

    printf '%s\n' "${report}" >> "${RESULTS_DIR}/envoy-kae-runtime-check.txt"
    if [[ "${report}" == *NO_ENVOY_PROCESS* ]] || [[ "${report}" != *loaded:* ]]; then
        log_message "ERROR: no Envoy process has the KAE engine loaded: ${report//$'\n'/ }"
        return 40
    fi
    if [[ "${report}" == *missing:* ]]; then
        log_message "ERROR: some Envoy processes did not load the KAE engine: ${report//$'\n'/ }"
        return 40
    fi
    log_message "verified the KAE engine is mapped in every Envoy process: ${report//$'\n'/ }"
}

wait_for_https_service() {
    local url="$1" attempts=30
    while (( attempts > 0 )); do
        if curl --silent --show-error --fail --insecure "${url}" >/dev/null; then
            return 0
        fi
        sleep 1
        ((attempts--))
    done
    log_message "ERROR: Envoy service did not become ready: ${url}"
    return 40
}

start_envoy_runtime() {
    initialize_runtime || return $?
    [[ -x "${ENVOY_BIN}" && -x "${K6_BIN}" ]] || {
        log_message "ERROR: Envoy build artifacts are unavailable"
        return 40
    }
    [[ ! -e "${RUNTIME_DIR}" ]] || {
        log_message "ERROR: Envoy runtime directory is not clean: ${RUNTIME_DIR}"
        return 20
    }
    prepare_envoy_container_image || return $?
    write_runtime_configurations || {
        log_message "ERROR: failed to generate isolated Envoy runtime configurations"
        return 40
    }
    start_envoy_container || return $?
    start_envoy_process backend "${RUNTIME_DIR}/backend.yaml" || return $?
    start_envoy_process direct "${RUNTIME_DIR}/direct.yaml" || return $?
    start_envoy_process proxy "${RUNTIME_DIR}/proxy.yaml" || return $?
    wait_for_https_service "https://127.0.0.1:${ENVOY_DIRECT_PORT}/" || return $?
    wait_for_https_service "https://127.0.0.1:${ENVOY_PROXY_PORT}/" || return $?
    if [[ "${PERF_VARIANT}" == optimized ]]; then
        verify_kae_loaded_in_envoy || return $?
    fi
    log_message "Envoy direct-response and reverse-proxy scenarios are ready inside ${ENVOY_CONTAINER_NAME}: backend ${ENVOY_BACKEND_PORT}, direct ${ENVOY_DIRECT_PORT}, proxy ${ENVOY_PROXY_PORT}"
}
