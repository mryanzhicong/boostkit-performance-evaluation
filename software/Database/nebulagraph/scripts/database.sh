#!/usr/bin/env bash

nebulagraph_set_resources() {
    local spec="$1" cpus memory layout database_cpus database_node
    case "${spec}" in
        4C16G) cpus=4; memory=16g ;;
        16C64G) cpus=16; memory=64g ;;
        *) return 10 ;;
    esac
    layout="$(python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); print(d["database_" + sys.argv[2] + "c"],d["database_numa"])' \
        "${RESULTS_DIR}/cpu-layout.json" "${cpus}")" || return 40
    read -r database_cpus database_node <<< "${layout}"
    docker update --cpuset-cpus "${database_cpus}" --cpuset-mems "${database_node}" --cpus "${cpus}" \
        --memory "${memory}" --memory-swap "${memory}" "${NEBULA_DB_ID}" >/dev/null || return 40
}

nebulagraph_console() {
    local query="$1" output
    if ! output="$(nebulagraph_query "${query}" 2>&1)"; then
        printf '%s\n' "${output}" >&2
        return 40
    fi
    if grep -Eq '^(\[(ERROR|WARN)\]|Error:|[[:space:]]*ExecutionError:|[[:space:]]*SyntaxError:)|\[ERROR([[:space:]]|\])' <<< "${output}"; then
        printf '%s\n' "${output}" >&2
        return 40
    fi
    printf '%s\n' "${output}"
}

nebulagraph_docker_port_ready() {
    local port="$1" i
    for ((i=0; i<120; i++)); do
        if db_exec bash -c 'exec 3<>"/dev/tcp/127.0.0.1/$1"' nebulagraph "${port}" 2>/dev/null; then
            return 0
        fi
        sleep 1
    done
    nebulagraph_error "daemon port ${port} did not open"
    return 40
}

nebulagraph_start_daemon() {
    local role="$1" binary="${PERF_WORK_DIR}/bin/nebula-$1"
    local -a extra=()
    case "${role}" in
        metad) extra+=("--data_path=${NEBULA_LIVE}/meta") ;;
        storaged) extra+=("--data_path=${NEBULA_LIVE}/storage") ;;
        graphd) binary=/usr/local/nebula/bin/nebula-graphd; extra+=(--enable_authorize=true) ;;
    esac
    [[ ! -e "${PERF_WORK_DIR}/db-run/${role}.started" ]] || return 40
    mkdir -p -- "${PERF_WORK_DIR}/db-run" || return 40
    # FileBasedClusterIdMan persists the cluster id with a RELATIVE path
    # ("cluster.id"), so the daemon's working directory must be writable by
    # the container user: docker exec otherwise starts in the image WORKDIR
    # (/usr/local/nebula, root-owned) and storaged dies with
    # "Open file error, file cluster.id, error Permission denied". The
    # daemons also resolve their timezone datafile at the RELATIVE path
    # share/resources/date_time_zonespec.csv from the same working
    # directory, so link the image's share tree into the writable one.
    db_exec bash -c "ln -sfn /usr/local/nebula/share '${PERF_WORK_DIR}/db-run/share'" || true
    docker exec --detach --workdir "${PERF_WORK_DIR}/db-run" "${NEBULA_DB_ID}" bash -c '
        printf "%s\n" "$$" > "$1" || exit 1
        logfile=$2
        shift 2
        exec "$@" >> "$logfile" 2>&1
    ' nebulagraph "${PERF_WORK_DIR}/db-run/${role}.started" "${PERF_WORK_DIR}/db-logs/${role}-console.log" \
        "${binary}" "--flagfile=${PERF_WORK_DIR}/conf/nebula-${role}.conf" \
        --daemonize=false --containerized=true --local_ip=127.0.0.1 --meta_server_addrs=127.0.0.1:9559 \
        "--log_dir=${PERF_WORK_DIR}/db-logs" "--pid_file=${PERF_WORK_DIR}/db-run/${role}.pid" "${extra[@]}" || return 40
}

nebulagraph_start_db() {
    nebulagraph_start_daemon metad && nebulagraph_docker_port_ready 9559 &&
        nebulagraph_start_daemon storaged &&
        nebulagraph_start_daemon graphd && nebulagraph_docker_port_ready 9669
}

nebulagraph_wait_query() {
    local query="$1" pattern="$2" limit="$3" i output
    for ((i=0; i<limit; i++)); do
        if output="$(nebulagraph_console "${query}" 2>/dev/null)" && grep -Eq "${pattern}" <<< "${output}"; then
            printf '%s\n' "${output}"
            return 0
        fi
        sleep 1
    done
    nebulagraph_error "query readiness timed out: ${query}"
    return 40
}

nebulagraph_ready_for_load() {
    # An ONLINE host can still be electing leaders after copying its data back.
    # The indexed lookup fans out to all partitions and fails if any leader
    # cannot serve reads.
    nebulagraph_wait_query 'SHOW HOSTS;' '"ONLINE"[[:space:]]*\|[[:space:]]*30[[:space:]]*\|' 120 || return $?
    nebulagraph_wait_query 'USE snb_sf10; LOOKUP ON Tagclass WHERE Tagclass.name == "_boostkit_readiness_" YIELD id(vertex) AS readiness;' \
        'Execution succeeded|Got [0-9]+ rows|Empty set' 120
}

nebulagraph_stop_db() {
    local role status=0
    for role in graphd storaged metad; do
        db_exec bash -c '
            pidfile=$1
            role=$2
            [[ -f "$pidfile" ]] || exit 0
            read -r pid < "$pidfile"
            [[ "$pid" =~ ^[1-9][0-9]*$ && "$pid" -gt 1 ]] || exit 1
            if [[ -r "/proc/$pid/cmdline" ]] &&
               tr "\000" "\n" < "/proc/$pid/cmdline" | grep -Eq "/nebula-${role}$"; then
                kill -TERM "$pid" || exit 1
                for ((i=0; i<60; i++)); do
                    if ! kill -0 "$pid" 2>/dev/null ||
                       [[ "$(awk "/^State:/ {print \$2}" "/proc/$pid/status" 2>/dev/null)" == Z ]]; then
                        break
                    fi
                    sleep 1
                done
                [[ "$i" -lt 60 ]] || exit 1
            elif [[ -e "/proc/$pid/cmdline" ]] && [[ -s "/proc/$pid/cmdline" ]]; then
                exit 1
            fi
            rm -- "$pidfile"
        ' nebulagraph "${PERF_WORK_DIR}/db-run/${role}.started" "${role}" || status=40
    done
    return "${status}"
}

nebulagraph_snapshot() {
    mkdir -- "${NEBULA_BASELINE}" || return 40
    cp -a --reflink=auto "${NEBULA_LIVE}/." "${NEBULA_BASELINE}/" || return 40
    (cd "${NEBULA_BASELINE}" && find . -type f -print0 | LC_ALL=C sort -z | xargs -0 sha256sum) \
        > "${PERF_WORK_DIR}/baseline.sha256"
}

nebulagraph_restore() {
    [[ -s "${PERF_WORK_DIR}/baseline.sha256" && -d "${NEBULA_BASELINE}" ]] || return 50
    [[ ! -e "${PERF_WORK_DIR}/db-run/graphd.started" &&
       ! -e "${PERF_WORK_DIR}/db-run/metad.started" &&
       ! -e "${PERF_WORK_DIR}/db-run/storaged.started" ]] || return 50
    find "${NEBULA_LIVE}" -mindepth 1 -maxdepth 1 -exec rm -rf -- {} + || return 50
    cp -a --reflink=auto "${NEBULA_BASELINE}/." "${NEBULA_LIVE}/" || return 50
    (cd "${NEBULA_LIVE}" && sha256sum -c --status "${PERF_WORK_DIR}/baseline.sha256") || return 50
}

nebulagraph_baseline_counts() {
    local report="$1"
    nebulagraph_console 'USE snb_sf10; SHOW STATS;' | tee "${report}" || return 40
    if ! grep -Eq '^\|[[:space:]]*"Space"[[:space:]]*\|[[:space:]]*"vertices"[[:space:]]*\|[[:space:]]*29987835[[:space:]]*\|' "${report}" ||
       ! grep -Eq '^\|[[:space:]]*"Space"[[:space:]]*\|[[:space:]]*"edges"[[:space:]]*\|[[:space:]]*176623433[[:space:]]*\|' "${report}"; then
        nebulagraph_error "SF10 graph counts do not match the expected dataset; see ${report}"
        return 40
    fi
}
