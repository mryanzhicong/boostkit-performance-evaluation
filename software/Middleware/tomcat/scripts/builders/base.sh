#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

tomcat_download() {
    local url="$1" destination="$2"
    local -a proxy=()
    [[ -z "${PERF_PROXY:-}" ]] || proxy=(--proxy "${PERF_PROXY}")
    log_message "downloading ${url}" || return $?
    curl -fsSL --retry 2 --retry-max-time 300 --connect-timeout 15 --max-time 900 \
        "${proxy[@]}" --output "${destination}.part" "${url}" &&
        mv -- "${destination}.part" "${destination}"
}

tomcat_load_image() {
    local archive="openEuler-docker.${EXPECTED_ARCH}.tar.xz"
    local url="https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/${EXPECTED_ARCH}/${archive}"
    local mirror_url="https://mirrors.huaweicloud.com/openeuler/openEuler-24.03-LTS-SP4/docker_img/${EXPECTED_ARCH}/${archive}"
    local checksum loaded reference architecture path="${TOMCAT_IMAGE_DIR}/${archive}"
    if [[ ! -e "${path}" ]]; then
        path="${PERF_WORK_DIR}/${archive}"
        tomcat_download "${mirror_url}" "${path}" ||
            tomcat_download "${url}" "${path}" || return 30
    fi
    [[ -f "${path}" && -s "${path}" ]] || return 30
    case "${EXPECTED_ARCH}" in
        x86_64) checksum=4ef566402b9da32bf156b18bfc95f8ac14eb956bc940237fcc9d46aaf4955c34 ;;
        aarch64) checksum=d503890430ad45e5c1b405e0ae988b5650dd717d5916c40e79d83de5e7478da0 ;;
    esac
    printf '%s  %s\n' "${checksum,,}" "${path}" | sha256sum -c --status || { tomcat_error 'image checksum mismatch'; return 30; }
    loaded="$(docker load --input "${path}")" || return 30
    reference="$(sed -nE 's/^Loaded image( ID)?: (.+)$/\2/p' <<< "${loaded}")"
    [[ -n "${reference}" && "${reference}" != *$'\n'* ]] || { tomcat_error "expected one loaded image: ${loaded}"; return 30; }
    TOMCAT_IMAGE="$(docker image inspect --format '{{.Id}}' "${reference}")" || return 30
    architecture="$(docker image inspect --format '{{.Architecture}}' "${TOMCAT_IMAGE}")" || return 30
    case "${EXPECTED_ARCH}:${architecture}" in x86_64:amd64|aarch64:arm64) ;; *) tomcat_error 'image architecture mismatch'; return 30 ;; esac
    printf '%s\n' "${TOMCAT_IMAGE}" > "${RESULTS_DIR}/container-image.txt"
}

tomcat_prepare_package() {
    local archive="apache-tomcat-${SOFTWARE_VERSION}.tar.gz"
    local suffix="tomcat/tomcat-11/v${SOFTWARE_VERSION}/bin/${archive}"
    local destination="${PERF_WORK_DIR}/${archive}"
    if [[ -e "${TOMCAT_PACKAGE_DIR}/${archive}" ]]; then
        cp -- "${TOMCAT_PACKAGE_DIR}/${archive}" "${destination}" || return 30
    else
        tomcat_download "https://mirrors.huaweicloud.com/apache/${suffix}" "${destination}" ||
            tomcat_download "https://dlcdn.apache.org/${suffix}" "${destination}" ||
            tomcat_download "https://archive.apache.org/dist/${suffix}" "${destination}" || return 30
    fi
    printf '%s  %s\n' "${TOMCAT_PACKAGE_SHA512}" "${destination}" | sha512sum -c --status || {
        tomcat_error 'Tomcat archive SHA-512 mismatch'; return 30;
    }
}

build_tomcat_base() {
    local -a mounts=() dnf_options=(-y)
    local release version archive="apache-tomcat-${SOFTWARE_VERSION}.tar.gz"
    [[ "${EXPECTED_ARCH}" == "$(uname -m)" ]] || { tomcat_error 'runner architecture mismatch'; return 30; }
    mkdir -p -- "${PERF_WORK_DIR}/home" "${PERF_WORK_DIR}/tmp" "${RESULTS_DIR}" || return 30
    log_message "build Tomcat ${SOFTWARE_VERSION} for ${EXPECTED_ARCH} (run ${PERF_RUN_ID})" || return 30
    docker info >/dev/null || { tomcat_error 'accessible Docker daemon required'; return 30; }
    if [[ -e "${TOMCAT_CIDFILE}" ]] || docker container inspect "${TOMCAT_CONTAINER}" >/dev/null 2>&1; then
        tomcat_error 'refusing to reuse task container or container ID file'; return 40
    fi
    log_message 'prepare and verify Tomcat Core and openEuler image' || return 30
    tomcat_prepare_package || return $?
    tomcat_load_image || return $?
    if [[ -n "${PERF_PROXY:-}" ]]; then
        dnf_options+=("--setopt=proxy=${PERF_PROXY}")
        if [[ -d "${TOMCAT_CA_DIR}" ]]; then
            mounts+=(--mount "type=bind,source=${TOMCAT_CA_DIR},target=/etc/pki/ca-trust/source/anchors,readonly")
        fi
    fi
    docker create --name "${TOMCAT_CONTAINER}" --cidfile "${TOMCAT_CIDFILE}" \
        --label "boostkit.tomcat.run-id=${PERF_RUN_ID}" --network bridge --init \
        --user "$(id -u):$(id -g)" --env "HOME=${PERF_WORK_DIR}/home" --env "TMPDIR=${PERF_WORK_DIR}/tmp" \
        --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
        --mount "type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR}" \
        "${mounts[@]}" "${TOMCAT_IMAGE}" sleep infinity >/dev/null || return 40
    tomcat_check_owner || return $?
    docker start "${TOMCAT_CID}" >/dev/null || return 40
    log_message "build container ${TOMCAT_CONTAINER} (${TOMCAT_CID})" || return 30
    release="$(tomcat_exec cat /etc/os-release)" || return 30
    grep -Eq '^ID="?openEuler"?$' <<< "${release}" &&
        grep -Eq '^VERSION=.*24\.03.*LTS-SP4' <<< "${release}" || { tomcat_error 'unexpected container distribution'; return 30; }
    if (("${#mounts[@]}")); then
        docker exec --user 0 "${TOMCAT_CID}" update-ca-trust extract || return 30
    fi
    log_message 'install OpenJDK 17 and ApacheBench in the container' || return 30
    docker exec --user 0 -e HOME=/root -e TMPDIR=/tmp "${TOMCAT_CID}" \
        dnf "${dnf_options[@]}" install java-17-openjdk-devel httpd-tools curl tar gzip 2>&1 | tee "${RESULTS_DIR}/build.log" || return 30
    tomcat_exec tar --no-same-owner -xzf "${PERF_WORK_DIR}/${archive}" -C "${PERF_WORK_DIR}" || return 30
    cp -- "${TOMCAT_CASE_DIR}/scripts/PayloadServlet.java" "${PERF_WORK_DIR}/PayloadServlet.java" || return 30
    tomcat_exec mkdir -p "${TOMCAT_HOME}/webapps/benchmark/WEB-INF/classes" || return 30
    log_message 'compile the benchmark servlet in the container' || return 30
    tomcat_exec javac --release 17 -cp "${TOMCAT_HOME}/lib/servlet-api.jar" \
        -d "${TOMCAT_HOME}/webapps/benchmark/WEB-INF/classes" "${PERF_WORK_DIR}/PayloadServlet.java" 2>&1 | tee -a "${RESULTS_DIR}/build.log" || return 30
    printf '0123456789abcdef%.0s' {1..64} > "${PERF_WORK_DIR}/payload.bin" || return 30
    tomcat_exec sed -i 's/<Connector port="8080" protocol="HTTP\/1.1"/<Connector address="127.0.0.1" port="8080" protocol="HTTP\/1.1"/' \
        "${TOMCAT_HOME}/conf/server.xml" || return 30
    tomcat_exec grep -Fq '<Connector address="127.0.0.1" port="8080"' "${TOMCAT_HOME}/conf/server.xml" || return 30
    sha256sum -- "${PERF_WORK_DIR}/payload.bin" | cut -d ' ' -f 1 > "${RESULTS_DIR}/payload-sha256.txt" || return 30
    tomcat_exec ab -V > "${RESULTS_DIR}/ab-version.txt" || return 30
    tomcat_exec rpm -q --qf '%{NAME} %{VERSION}-%{RELEASE}\n' java-17-openjdk-headless httpd-tools \
        > "${RESULTS_DIR}/runtime-packages.txt" || return 30
    tomcat_exec "${TOMCAT_HOME}/bin/version.sh" > "${RESULTS_DIR}/tomcat-version.txt" 2>&1 || return 30
    version="$(sed -nE 's/^Server version: Apache Tomcat\/(.*)$/\1/p' "${RESULTS_DIR}/tomcat-version.txt")"
    [[ "${version}" == "${SOFTWARE_VERSION}" ]] || { tomcat_error "unexpected Tomcat version: ${version}"; return 30; }
    printf '%s\n' "${version}" > "${PERF_ACTUAL_VERSION_FILE}" || return 30
    log_message "verified Tomcat version ${version}"
}
