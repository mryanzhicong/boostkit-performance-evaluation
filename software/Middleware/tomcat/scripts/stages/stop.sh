#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

stop_tomcat_runtime() {
    local active status=0
    tomcat_paths || return $?
    [[ -f "${TOMCAT_CIDFILE}" ]] || return 0
    active="$(docker container ls -a --filter "name=^/${TOMCAT_CONTAINER}$" --format '{{.ID}}')" || return 70
    if [[ -z "${active}" ]]; then
        rm -- "${TOMCAT_CIDFILE}"
        return $?
    fi
    tomcat_check_owner || return 70
    mkdir -p -- "${RESULTS_DIR}/tomcat-logs" || return 70
    log_message "stop Tomcat container ${TOMCAT_CID}" || status=70
    docker logs "${TOMCAT_CID}" > "${RESULTS_DIR}/tomcat-logs/container.log" 2>&1 || status=70
    if [[ -d "${TOMCAT_HOME}/logs" ]]; then
        cp -a -- "${TOMCAT_HOME}/logs/." "${RESULTS_DIR}/tomcat-logs/" || status=70
    fi
    if [[ "$(docker container inspect --format '{{.State.Running}}' "${TOMCAT_CID}")" == true ]]; then
        if [[ -f "${PERF_WORK_DIR}/catalina.pid" ]]; then
            docker exec -e "CATALINA_PID=${PERF_WORK_DIR}/catalina.pid" "${TOMCAT_CID}" \
                "${TOMCAT_HOME}/bin/catalina.sh" stop 10 -force \
                > "${RESULTS_DIR}/tomcat-logs/shutdown.log" 2>&1 || status=70
            if [[ -s "${PERF_WORK_DIR}/catalina.pid" ]]; then
                tomcat_error 'Tomcat shutdown did not clear the PID file'
                status=70
            fi
        fi
        docker stop --time 10 "${TOMCAT_CID}" >/dev/null || return 70
    fi
    if [[ -d "${TOMCAT_HOME}/logs" ]]; then
        cp -a -- "${TOMCAT_HOME}/logs/." "${RESULTS_DIR}/tomcat-logs/" || status=70
    fi
    docker rm "${TOMCAT_CID}" >/dev/null || return 70
    rm -- "${TOMCAT_CIDFILE}" || return 70
    log_message "removed Tomcat container ${TOMCAT_CID}" || status=70
    return "${status}"
}
