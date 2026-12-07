#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

HIVE_DEPENDENCIES=(tar gzip unzip xz curl coreutils findutils which procps-ng iproute
                    mariadb-server mariadb)

install_dependencies() {
    local -a dnf_options=()
    [[ -n "${PERF_PROXY}" ]] && dnf_options+=("--setopt=proxy=${PERF_PROXY}")
    log_message "installing Hive stack dependencies inside the private container"
    container_exec_root dnf "${dnf_options[@]}" install -y "${HIVE_DEPENDENCIES[@]}" || {
        log_message "ERROR: failed to install dependencies in the Hive container"
        return 30
    }
}

# Fetch one archive: preset first (same file name), otherwise the upstream URL.
fetch_package() {
    local name="$1" url="$2" target="$3"
    container_exec env "NAME=${name}" "URL=${url}" "TARGET=${target}" \
        "OFFLINE=${HIVE_OFFLINE_DIR}" "PROXY=${PERF_PROXY}" bash -c '
        set -euo pipefail
        mkdir -p "$(dirname "${TARGET}")"
        if [[ -s "${OFFLINE}/${NAME}" ]]; then
            echo "[build] using local preset ${OFFLINE}/${NAME}"
            cp "${OFFLINE}/${NAME}" "${TARGET}"
        else
            url="${URL}"
            if [[ -n "${PROXY}" ]]; then
                url="${PROXY%/}/${URL}"
            fi
            echo "[build] downloading ${url}"
            curl -fsSL --retry 3 --retry-all-errors --connect-timeout 30 -o "${TARGET}" "${url}"
        fi
    ' || { log_message "ERROR: failed to fetch ${name}"; return 30; }
}

fetch_stack_packages() {
    local tez_name tez_url jdk_name jdk_url
    if [[ "${EXPECTED_ARCH}" == "aarch64" ]]; then
        tez_name="tez-${TEZ_VERSION}.tar.gz"; tez_url="${TEZ_ARM_URL}"
        jdk_name="OpenJDK8U-jdk_aarch64_linux_hotspot_${JDK_VERSION}b09.tar.gz"; jdk_url="${JDK_ARM_URL}"
    else
        tez_name="apache-tez-${TEZ_VERSION}-bin.tar.gz"; tez_url="${TEZ_X86_URL}"
        jdk_name="OpenJDK8U-jdk_x64_linux_hotspot_${JDK_VERSION}b09.tar.gz"; jdk_url="${JDK_X86_URL}"
    fi
    fetch_package "${jdk_name}" "${jdk_url}" "${PERF_WORK_DIR}/${jdk_name}" || return $?
    fetch_package "hadoop-${HADOOP_VERSION}.tar.gz" "${HADOOP_URL}" \
        "${PERF_WORK_DIR}/hadoop-${HADOOP_VERSION}.tar.gz" || return $?
    fetch_package "${tez_name}" "${tez_url}" "${PERF_WORK_DIR}/${tez_name}" || return $?
    fetch_package "apache-hive-${SOFTWARE_VERSION}-bin.tar.gz" "${HIVE_URL}" \
        "${PERF_WORK_DIR}/apache-hive-${SOFTWARE_VERSION}-bin.tar.gz" || return $?
    fetch_package "apache-zookeeper-${ZOOKEEPER_VERSION}-bin.tar.gz" "${ZK_URL}" \
        "${PERF_WORK_DIR}/apache-zookeeper-${ZOOKEEPER_VERSION}-bin.tar.gz" || return $?
    fetch_package "mysql-connector-java-5.1.49.jar" "${CONNECTOR_URL}" \
        "${PERF_WORK_DIR}/mysql-connector-java-5.1.49.jar" || return $?
}

extract_stack() {
    local tez_archive
    tez_archive="$( [[ "${EXPECTED_ARCH}" == "aarch64" ]] && echo "tez-${TEZ_VERSION}.tar.gz" || echo "apache-tez-${TEZ_VERSION}-bin.tar.gz" )"
    container_exec env "WORK=${PERF_WORK_DIR}" "JDK_ARCHIVE=$(basename "${JDK_ARM_URL}")" \
        "TEZ_ARCHIVE=${tez_archive}" "HADOOP_ARCHIVE=hadoop-${HADOOP_VERSION}.tar.gz" \
        "HIVE_ARCHIVE=apache-hive-${SOFTWARE_VERSION}-bin.tar.gz" \
        "ZK_ARCHIVE=apache-zookeeper-${ZOOKEEPER_VERSION}-bin.tar.gz" \
        "TEZ_HOME=${TEZ_HOME}" "JDK_HOME=${JAVA_HOME}" bash -c '
        set -euo pipefail
        cd "${WORK}"
        jdk_archive="$(ls -1 OpenJDK8U-jdk_*_linux_hotspot_*.tar.gz 2>/dev/null | head -n1)"
        [[ -n "${jdk_archive}" && -f "${jdk_archive}" ]] || { echo "JDK archive is missing" >&2; exit 1; }
        tar -xzf "${jdk_archive}" -C "${WORK}"
        if [[ ! -d "${JDK_HOME}" ]]; then
            extracted="$(find "${WORK}" -maxdepth 1 -type d -name "jdk8u*" | head -n1)"
            [[ -n "${extracted}" ]] && ln -sfn "${extracted}" "${JDK_HOME}"
        fi
        tar -xzf "${HADOOP_ARCHIVE}" -C "${WORK}"
        tar -xzf "${HIVE_ARCHIVE}" -C "${WORK}"
        tar -xzf "${ZK_ARCHIVE}" -C "${WORK}"
        tar -xzf "${TEZ_ARCHIVE}" -C "${WORK}"
        if [[ ! -d "${TEZ_HOME}" ]]; then
            extracted="$(find "${WORK}" -maxdepth 1 -type d \( -name "apache-tez-*" -o -name "tez-${TEZ_VERSION}" \) | head -n1)"
            [[ -n "${extracted}" ]] && ln -sfn "${extracted}" "${TEZ_HOME}" || { echo "Tez directory is missing" >&2; exit 1; }
        fi
    ' || { log_message "ERROR: failed to extract the Hive stack"; return 30; }
}

replace_tez_native_jars() {
    [[ "${EXPECTED_ARCH}" == "aarch64" ]] || return 0
    container_exec env "TEZ_HOME=${TEZ_HOME}" "SNAPPY_URL=${SNAPPY_ARM_URL}" \
        "LEVELDB_URL=${LEVELDB_ARM_URL}" "OFFLINE=${HIVE_OFFLINE_DIR}" bash -c '
        set -euo pipefail
        lib="${TEZ_HOME}/lib"
        snappy="${lib}/snappy-java-1.0.5.jar"
        leveldb="${lib}/leveldbjni-all-1.8.jar"
        if [[ -s "${OFFLINE}/snappy-java-1.0.5.jar" ]]; then
            cp "${OFFLINE}/snappy-java-1.0.5.jar" "${snappy}"
        else
            curl -fsSL --retry 3 -o "${snappy}" "${SNAPPY_URL}"
        fi
        if [[ -s "${OFFLINE}/leveldbjni-all-1.8.jar" ]]; then
            cp "${OFFLINE}/leveldbjni-all-1.8.jar" "${leveldb}"
        else
            curl -fsSL --retry 3 -o "${leveldb}" "${LEVELDB_URL}"
        fi
        ls -l "${snappy}" "${leveldb}" >/dev/null
    ' || { log_message "ERROR: failed to replace the ARM Tez native jars"; return 30; }
    log_message "replaced Tez native jars with the ARM builds"
}

stage_testbench() {
    container_exec env "OFFLINE=${HIVE_OFFLINE_DIR}" "ARCH=${EXPECTED_ARCH}" \
        "DEST=${HIVE_TESTBENCH_DIR}" bash -c '
        set -euo pipefail
        shopt -s nullglob
        candidates=()
        for f in "${OFFLINE}"/hive-testbench*.tar.gz "${OFFLINE}"/hive-testbench*.tgz; do
            [[ -f "${f}" ]] || continue
            case "${ARCH}" in
                aarch64) [[ "${f}" == *arm* || "${f}" == *aarch64* ]] && candidates+=("${f}") ;;
                *) [[ "${f}" == *x86* || "${f}" == *amd64* ]] && candidates+=("${f}") ;;
            esac
        done
        if (( ${#candidates[@]} == 0 )); then
            echo "hive-testbench preset for ${ARCH} is missing under ${OFFLINE}" >&2
            ls -1 "${OFFLINE}" 2>/dev/null | head -n 20 >&2 || true
            exit 1
        fi
        rm -rf "${DEST}"; mkdir -p "${DEST}"
        tar -xzf "${candidates[0]}" -C "${DEST}" --strip-components=1
        test -d "${DEST}/sample-queries-tpcds" -o -d "${DEST}/sample-queries-tpcds-hdp3" \
            || { echo "hive-testbench package has no sample-queries directory" >&2; exit 1; }
    ' || { log_message "ERROR: failed to stage the hive-testbench preset"; return 30; }
    log_message "staged hive-testbench preset from ${HIVE_OFFLINE_DIR}"
}

verify_stack() {
    local hadoop_version hive_version
    hadoop_version="$(container_exec env "JAVA_HOME=${JAVA_HOME}" "PATH=${JAVA_HOME}/bin:${HADOOP_HOME}/bin:${HIVE_PKG_HOME}/bin:/usr/bin:/bin" \
        hadoop version 2>&1 | head -n 1)" || true
    hive_version="$(container_exec env "JAVA_HOME=${JAVA_HOME}" "HADOOP_HOME=${HADOOP_HOME}" \
        "PATH=${JAVA_HOME}/bin:${HIVE_PKG_HOME}/bin:/usr/bin:/bin" hive --version 2>&1 | head -n 2 | tr '\n' ' ')" || true
    [[ "${hadoop_version}" == *"${HADOOP_VERSION}"* ]] || {
        log_message "ERROR: Hadoop does not report ${HADOOP_VERSION}: ${hadoop_version:-no output}"; return 40; }
    [[ "${hive_version}" == *"${SOFTWARE_VERSION}"* ]] || {
        log_message "ERROR: Hive does not report ${SOFTWARE_VERSION}: ${hive_version:-no output}"; return 40; }
    printf '%s\n' "${SOFTWARE_VERSION}" > "${PERF_ACTUAL_VERSION_FILE}" || return 40
    log_message "verified ${hadoop_version} and ${hive_version}"
}

build_hive_base() {
    initialize_runtime || return $?
    [[ ! -e "${HADOOP_HOME}" && ! -e "${HIVE_PKG_HOME}" && ! -e "${HIVE_RUNTIME_DIR}" ]] || {
        log_message "ERROR: Hive build paths are not clean under ${PERF_WORK_DIR}"; return 20; }
    require_hive_container || return $?
    install_dependencies || return $?
    fetch_stack_packages || return $?
    extract_stack || return $?
    replace_tez_native_jars || return $?
    stage_testbench || return $?
    verify_stack || return $?
    log_message "Hive ${SOFTWARE_VERSION} base build finished in ${HIVE_CONTAINER_NAME}"
}
