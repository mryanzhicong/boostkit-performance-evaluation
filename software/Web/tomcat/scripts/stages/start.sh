#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

start_tomcat_runtime() {
    local attempt
    tomcat_paths && tomcat_check_running || return $?
    log_message "start Tomcat in container ${TOMCAT_CID}" || return 40
    docker exec -e "CATALINA_PID=${PERF_WORK_DIR}/catalina.pid" "${TOMCAT_CID}" \
        "${TOMCAT_HOME}/bin/catalina.sh" start || return 40
    for ((attempt = 0; attempt < 60; attempt++)); do
        if tomcat_probe 2>/dev/null; then
            log_message "Tomcat is ready at ${TOMCAT_URL}"
            return $?
        fi
        sleep 1
    done
    tomcat_error "Servlet did not return the expected HTTP 200 response and payload; see ${TOMCAT_HOME}/logs/catalina.out"
    return 40
}
