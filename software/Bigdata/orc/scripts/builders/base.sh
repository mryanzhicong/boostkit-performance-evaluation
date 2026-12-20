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

prepare_orc_build_container() {
    require_or_docker || return 30
    start_or_container || return $?
    if ! or_container_exec_root dnf --setopt=install_weak_deps=False install -y \
        java-17-openjdk-devel git tar gzip diffutils findutils coreutils \
        sed gawk grep util-linux file binutils python3 \
        >"${LOG_DIR}/container-packages.log" 2>&1; then
        log_message "ERROR: failed to install the container build packages"
        tail -n 40 -- "${LOG_DIR}/container-packages.log" | while IFS= read -r line; do log_message "  ${line}"; done
        return 30
    fi
    log_message "container build packages are installed"
}

acquire_upstream_source() {
    local local_repo=""
    if [[ -d "${OR_OFFLINE_DIR}/orc.git" ]]; then
        local_repo="${OR_OFFLINE_DIR}/orc.git"
    elif [[ -d "${OR_OFFLINE_DIR}/orc/.git" ]]; then
        local_repo="${OR_OFFLINE_DIR}/orc"
    fi
    if [[ -e "${OR_SOURCE_DIR}" ]]; then
        log_message "ERROR: refusing to clone into non-empty source directory: ${OR_SOURCE_DIR}"
        return 30
    fi
    if [[ -n "${local_repo}" ]]; then
        log_message "cloning apache/orc from offline mirror: ${local_repo}"
        if ! or_container_exec git clone --no-checkout "${local_repo}" "${OR_SOURCE_DIR}"; then
            rm -rf -- "${OR_SOURCE_DIR}"
            log_message 'WARNING: offline git mirror clone failed, falling back to upstream GitHub'
        elif ! or_container_exec git -C "${OR_SOURCE_DIR}" checkout --detach "${OR_TAG}"; then
            rm -rf -- "${OR_SOURCE_DIR}"
            log_message "WARNING: offline git mirror missing tag ${OR_TAG}, falling back to upstream GitHub"
        else
            return 0
        fi
    fi
    local url
    local -a sources=()
    if [[ "${OR_REPO_URL}" != "https://github.com/apache/orc.git" ]]; then
        sources+=("${OR_REPO_URL}")
    fi
    sources+=("${OR_REPO_FALLBACK_URLS[@]}")
    if [[ "${OR_REPO_URL}" == "https://github.com/apache/orc.git" ]]; then
        sources+=("${OR_REPO_URL}")
    fi
    for url in "${sources[@]}"; do
        [[ -n "${url}" ]] || continue
        rm -rf -- "${OR_SOURCE_DIR}"
        log_message "cloning unmodified upstream apache/orc (${OR_TAG}) inside the private container: ${url}"
        if or_container_exec timeout "${OR_REPO_CLONE_TIMEOUT}" git clone --no-checkout "${url}" "${OR_SOURCE_DIR}" && \
            or_container_exec git -C "${OR_SOURCE_DIR}" checkout --detach "${OR_TAG}"; then
            return 0
        fi
        rm -rf -- "${OR_SOURCE_DIR}"
        log_message "WARNING: clone failed for ${url}; trying the next source"
    done
    log_message "ERROR: unable to clone apache/orc ${OR_TAG} from any source"
    return 30
}

verify_orc_build() {
    local uber_jar full_commit tag_commit
    [[ -d "${OR_SOURCE_DIR}" ]] || {
        log_message "ERROR: source directory is missing: ${OR_SOURCE_DIR}"
        return 30
    }
    full_commit="$(or_container_exec git -C "${OR_SOURCE_DIR}" rev-parse HEAD)" || return 30
    tag_commit="$(or_container_exec git -C "${OR_SOURCE_DIR}" rev-parse --verify "refs/tags/${OR_TAG}^{commit}" 2>/dev/null)" || tag_commit=""
    if [[ -z "${tag_commit}" || "${tag_commit}" != "${full_commit}" ]]; then
        log_message "ERROR: checked out commit (${full_commit}) is not the commit of tag ${OR_TAG} (${tag_commit:-missing})"
        return 30
    fi
    uber_jar="$(or_container_exec bash -c "ls ${OR_SOURCE_DIR}/java/bench/core/target/orc-benchmarks-core-*-uber.jar 2>/dev/null | head -n 1")" || uber_jar=""
    [[ -n "${uber_jar}" ]] || {
        log_message "ERROR: the bench/core uber jar was not built"
        or_container_exec bash -c "ls ${OR_SOURCE_DIR}/java/bench/core/target/ 2>/dev/null" | while IFS= read -r line; do log_message "  ${line}"; done
        return 30
    }
    OR_UBER_JAR="${uber_jar}"
    printf '%s\n' "${OR_UBER_JAR}" > "${OR_UBER_JAR_FILE}" || return 30
    mkdir -p "$(dirname "${PERF_ACTUAL_VERSION_FILE}")"
    printf 'orc %s (%s)\n' "${SOFTWARE_VERSION}" "${full_commit}" > "${PERF_ACTUAL_VERSION_FILE}" || return 30
    printf '%s\n' "${full_commit}" > "${RESULTS_DIR}/source-commit.txt"
    log_message "orc ${SOFTWARE_VERSION} build verified (uber jar ${OR_UBER_JAR})"
}

build_orc_base() {
    local started
    initialize_runtime || return $?
    check_architecture || return $?
    prepare_orc_build_container || return $?

    acquire_upstream_source || return $?

    log_message "building the upstream bench/core uber jar with the maven wrapper (log: logs/mvn-build.log)"
    started=$(date +%s)
    if ! or_container_exec_at "${OR_SOURCE_DIR}/java" \
        env MAVEN_OPTS="-Xmx2g" \
        ./mvnw -pl bench/core -am package -Pbenchmark -DskipTests \
        -Dmaven.repo.local="${PERF_WORK_DIR}/m2" \
        >"${LOG_DIR}/mvn-build.log" 2>&1; then
        log_message "ERROR: maven build failed after $(( $(date +%s) - started ))s"
        log_message "---- tail of logs/mvn-build.log ----"
        tail -n 60 -- "${LOG_DIR}/mvn-build.log" | while IFS= read -r line; do log_message "  ${line}"; done
        log_message "---- end of logs/mvn-build.log ----"
        return 30
    fi

    verify_orc_build || return $?
}
