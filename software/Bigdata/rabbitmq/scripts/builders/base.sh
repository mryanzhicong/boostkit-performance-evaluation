#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

check_architecture() {
    local actual expected
    actual="$(normalize_architecture "$(uname -m)")"
    expected="$(normalize_architecture "${EXPECTED_ARCH}")"
    [[ "${actual}" == "${expected}" ]] || {
        log_message "ERROR: expected architecture ${expected}, runner is ${actual}"
        return 20
    }
}

require_host_transfer_commands() {
    local command_name
    for command_name in curl sha256sum tar xz; do
        command -v "${command_name}" >/dev/null 2>&1 || {
            log_message "ERROR: required host command is unavailable: ${command_name}"
            return 30
        }
    done
}

prepare_rabbitmq_build_container() {
    require_rq_docker || return 30
    start_rq_container || return $?
    if ! rq_container_exec_root dnf --setopt=install_weak_deps=False install -y \
        erlang java-17-openjdk-headless tar gzip diffutils findutils coreutils \
        sed gawk grep util-linux file python3 hostname \
        >"${LOG_DIR}/container-packages.log" 2>&1; then
        log_message "ERROR: failed to install the container build packages"
        tail -n 40 -- "${LOG_DIR}/container-packages.log" | while IFS= read -r line; do log_message "  ${line}"; done
        return 30
    fi
    log_message "container build packages are installed"
}

verify_rabbitmq_build() {
    local otp_release dir_ok
    dir_ok=0
    [[ -d "${RQ_SERVER_HOME}" ]] && dir_ok=1
    [[ "${dir_ok}" -eq 1 ]] || {
        log_message "ERROR: rabbitmq server directory is missing: ${RQ_SERVER_HOME}"
        return 30
    }
    [[ -x "${RQ_SERVER_HOME}/sbin/rabbitmq-server" ]] || {
        log_message "ERROR: rabbitmq-server launcher is missing: ${RQ_SERVER_HOME}/sbin/rabbitmq-server"
        return 30
    }
    [[ -f "${RQ_PERF_JAR}" ]] || {
        log_message "ERROR: perf-test jar is missing: ${RQ_PERF_JAR}"
        return 30
    }
    otp_release="$(rq_container_exec erl -noshell -eval 'io:format("~s~n",[erlang:system_info(otp_release)]), halt().' 2>/dev/null)" || {
        log_message "ERROR: cannot read the container OTP release"
        return 30
    }
    log_message "container OTP release: ${otp_release}"
    rq_container_exec test -x "$(command -v java)" || {
        log_message "ERROR: java is unavailable in the container"
        return 30
    }
    rq_container_exec java -version > /dev/null 2>&1 || {
        log_message "ERROR: java -version failed in the container"
        return 30
    }
    mkdir -p "$(dirname "${PERF_ACTUAL_VERSION_FILE}")"
    printf 'rabbitmq-%s + perf-test-%s (OTP %s)\n' \
        "${RQ_SERVER_VERSION}" "${RQ_PERF_VERSION}" "${otp_release}" \
        > "${PERF_ACTUAL_VERSION_FILE}" || return 30
    log_message "rabbitmq ${RQ_SERVER_VERSION} + perf-test ${RQ_PERF_VERSION} verified (OTP ${otp_release})"
}

build_rabbitmq_base() {
    initialize_runtime || return $?
    check_architecture || return $?
    require_host_transfer_commands || return $?
    prepare_rabbitmq_build_container || return $?

    download_pinned "${RQ_SERVER_BASE_URL}" "${RQ_SERVER_ARCHIVE_NAME}" \
        "${RQ_SERVER_ARCHIVE_SHA256}" \
        "${PERF_WORK_DIR}/${RQ_SERVER_ARCHIVE_NAME}" "${RQ_OFFLINE_DIR}" || return $?
    download_pinned "${RQ_PERF_BASE_URL}" "${RQ_PERF_JAR_NAME}" \
        "${RQ_PERF_JAR_SHA256}" "${RQ_PERF_JAR}" "${RQ_OFFLINE_DIR}" || return $?

    [[ ! -e "${RQ_SERVER_HOME}" ]] || {
        log_message "ERROR: refusing to overwrite an existing server directory: ${RQ_SERVER_HOME}"
        return 20
    }
    log_message "extracting ${RQ_SERVER_ARCHIVE_NAME}"
    rq_container_exec tar -C "${PERF_WORK_DIR}" -xJf "${PERF_WORK_DIR}/${RQ_SERVER_ARCHIVE_NAME}" || {
        log_message "ERROR: cannot extract ${RQ_SERVER_ARCHIVE_NAME}"
        return 30
    }

    verify_rabbitmq_build || return $?
}
