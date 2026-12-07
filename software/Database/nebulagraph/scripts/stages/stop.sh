#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"
source "${CASE_DIR}/scripts/database.sh"

stop_nebulagraph_runtime() {
    local role id remaining network_status status=0
    nebulagraph_paths || return $?
    [[ -f "${PERF_WORK_DIR}/network.id" || -f "${PERF_WORK_DIR}/db.cid" || -f "${PERF_WORK_DIR}/driver.cid" ]] || return 0
    mkdir -p -- "${RESULTS_DIR}/service-logs" || return 70
    for role in driver db; do
        [[ -f "${PERF_WORK_DIR}/${role}.cid" ]] || continue
        remaining="$(docker container ls -a --filter "id=$(cat "${PERF_WORK_DIR}/${role}.cid")" --format '{{.ID}}')" || return 70
        if [[ -z "${remaining}" ]]; then
            rm -- "${PERF_WORK_DIR}/${role}.cid" || status=70
            continue
        fi
        id="$(nebulagraph_container_id "${role}")" || { status=70; continue; }
        if [[ "${role}" == db && "$(docker container inspect --format '{{.State.Running}}' "${id}")" == true ]]; then
            NEBULA_DB_ID="${id}" nebulagraph_stop_db > "${RESULTS_DIR}/service-logs/nebulagraph-stop.log" 2>&1 || status=70
        fi
        docker logs "${id}" > "${RESULTS_DIR}/service-logs/${role}-container.log" 2>&1 || status=70
        if [[ "$(docker container inspect --format '{{.State.Running}}' "${id}")" == true ]]; then
            docker stop --time 45 "${id}" >/dev/null || { status=70; continue; }
        fi
        docker rm "${id}" >/dev/null && rm -- "${PERF_WORK_DIR}/${role}.cid" || status=70
    done
    if [[ -d "${PERF_WORK_DIR}/db-logs" ]]; then
        cp -a -- "${PERF_WORK_DIR}/db-logs/." "${RESULTS_DIR}/service-logs/" || status=70
    fi
    if [[ -s "${PERF_WORK_DIR}/network.id" ]]; then
        id="$(cat "${PERF_WORK_DIR}/network.id")" || return 70
        [[ "${id}" =~ ^[0-9a-f]{64}$ ]] || return 70
        remaining="$(docker network ls --filter "id=${id}" --format '{{.ID}}')" || return 70
        if [[ -n "${remaining}" ]]; then
            network_status="$(docker network inspect --format '{{.Name}} {{index .Labels "boostkit.nebulagraph.run-id"}}' "${id}")" || return 70
            [[ "${network_status}" == "${NEBULA_NETWORK} ${PERF_RUN_ID}" ]] || return 70
            docker network rm "${id}" >/dev/null || return 70
        fi
        rm -- "${PERF_WORK_DIR}/network.id" || status=70
    fi
    return "${status}"
}
