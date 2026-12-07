#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

ES_BUILD_DEPENDENCIES=(tar gzip unzip curl coreutils findutils which procps-ng)

install_build_dependencies() {
    local -a dnf_options=()
    if [[ -n "${PERF_PROXY}" ]]; then
        dnf_options+=("--setopt=proxy=${PERF_PROXY}")
    fi
    log_message "installing Elasticsearch runtime dependencies inside the private container"
    container_exec_root dnf "${dnf_options[@]}" install -y "${ES_BUILD_DEPENDENCIES[@]}" || {
        log_message "ERROR: failed to install dependencies in the Elasticsearch container"
        return 30
    }
}

fetch_elasticsearch_archive() {
    container_exec env \
        "ARCHIVE=${ES_ARCHIVE}" \
        "ARCHIVE_NAME=$(basename "${ES_ARCHIVE}")" \
        "OFFLINE=${ES_OFFLINE_DIR}" \
        "URL=${ES_DOWNLOAD_URL}" \
        "SHA512=${ES_SHA512}" \
        "PROXY=${PERF_PROXY}" \
        bash -c '
            set -euo pipefail
            mkdir -p "$(dirname "${ARCHIVE}")"
            if [[ -s "${OFFLINE}/${ARCHIVE_NAME}" ]]; then
                echo "[build] using local preset ${OFFLINE}/${ARCHIVE_NAME}"
                cp "${OFFLINE}/${ARCHIVE_NAME}" "${ARCHIVE}"
            else
                url="${URL}"
                if [[ -n "${PROXY}" ]]; then
                    url="${PROXY%/}/${URL}"
                fi
                echo "[build] downloading ${url}"
                curl -fsSL --retry 3 --retry-all-errors --connect-timeout 30 -o "${ARCHIVE}" "${url}"
            fi
            printf "%s  %s\n" "${SHA512}" "${ARCHIVE}" | sha512sum -c -
        ' || {
        log_message "ERROR: failed to fetch or verify ${ES_DOWNLOAD_URL}"
        return 30
    }
}

extract_elasticsearch() {
    container_exec env "ARCHIVE=${ES_ARCHIVE}" "WORK=${PERF_WORK_DIR}" "HOME_DIR=${ES_HOME}" bash -c '
        set -euo pipefail
        mkdir -p "${WORK}"
        tar -xzf "${ARCHIVE}" -C "${WORK}"
        test -x "${HOME_DIR}/bin/elasticsearch"
    ' || { log_message "ERROR: failed to extract the Elasticsearch archive"; return 30; }
}

stage_es_perf_tool() {
    local tool_src=""
    if [[ -d "${ES_OFFLINE_DIR}/es-perf" ]]; then
        tool_src="${ES_OFFLINE_DIR}/es-perf"
    elif compgen -G "${ES_OFFLINE_DIR}/es-perf*.zip" >/dev/null; then
        tool_src="${ES_OFFLINE_DIR}/$(basename "$(compgen -G "${ES_OFFLINE_DIR}/es-perf*.zip" | head -n1)")"
    fi
    [[ -n "${tool_src}" ]] || {
        log_message "ERROR: es-perf is not preset under ${ES_OFFLINE_DIR} (expected es-perf/ or es-perf*.zip)"
        return 30
    }
    container_exec env "TOOL_SRC=${tool_src}" "TOOL_DIR=${ES_TOOL_DIR}" bash -c '
        set -euo pipefail
        rm -rf "${TOOL_DIR}"
        mkdir -p "$(dirname "${TOOL_DIR}")"
        if [[ -d "${TOOL_SRC}" ]]; then
            cp -a "${TOOL_SRC}" "${TOOL_DIR}"
        else
            command -v unzip >/dev/null 2>&1 || { echo "unzip is required for es-perf.zip" >&2; exit 1; }
            mkdir -p "${TOOL_DIR}"
            unzip -q "${TOOL_SRC}" -d "${TOOL_DIR}"
        fi
        test -f "${TOOL_DIR}/conf/espara.properties"
        test -d "${TOOL_DIR}/libs"
    ' || { log_message "ERROR: failed to stage the es-perf tool"; return 30; }
    log_message "staged es-perf from ${tool_src}"
}

verify_elasticsearch_build() {
    local version_output
    version_output="$(container_exec "${ES_HOME}/bin/elasticsearch" --version 2>&1 || true)"
    if [[ "${version_output}" != *"${SOFTWARE_VERSION}"* ]]; then
        log_message "ERROR: built Elasticsearch does not report ${SOFTWARE_VERSION}: ${version_output:-no output}"
        return 40
    fi
    printf '%s\n' "${SOFTWARE_VERSION}" > "${PERF_ACTUAL_VERSION_FILE}" || return 40
    log_message "verified Elasticsearch build: ${version_output}"
}

build_elasticsearch_base() {
    initialize_runtime || return $?
    [[ ! -e "${ES_HOME}" && ! -e "${ES_RUNTIME_DIR}" ]] || {
        log_message "ERROR: Elasticsearch build paths are not clean under ${PERF_WORK_DIR}"
        return 20
    }
    require_elasticsearch_container || return $?
    install_build_dependencies || return $?
    fetch_elasticsearch_archive || return $?
    extract_elasticsearch || return $?
    stage_es_perf_tool || return $?
    verify_elasticsearch_build || return $?
    log_message "Elasticsearch ${SOFTWARE_VERSION} base build finished in ${ES_CONTAINER_NAME}"
}
