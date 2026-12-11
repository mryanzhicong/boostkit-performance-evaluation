#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

netty_download() {
    local url="$1" destination="$2"
    local -a proxy=()
    [[ -z "${PERF_PROXY:-}" ]] || proxy=(--proxy "${PERF_PROXY}")
    log_message "downloading ${url}" || return $?
    curl -fsSL --retry 2 --retry-max-time 120 --connect-timeout 15 --max-time 300 \
        "${proxy[@]}" --output "${destination}.part" "${url}" &&
        mv -- "${destination}.part" "${destination}"
}

netty_load_image() {
    local archive="openEuler-docker.${EXPECTED_ARCH}.tar.xz"
    local url="https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/${EXPECTED_ARCH}/${archive}"
    local checksum loaded reference architecture path="${NETTY_IMAGE_DIR}/${archive}"
    if [[ ! -e "${path}" ]]; then
        path="${PERF_WORK_DIR}/${archive}"
        netty_download "${url}" "${path}" || return 30
    fi
    [[ -f "${path}" && -s "${path}" ]] || return 30
    case "${EXPECTED_ARCH}" in
        x86_64) checksum=4ef566402b9da32bf156b18bfc95f8ac14eb956bc940237fcc9d46aaf4955c34 ;;
        aarch64) checksum=d503890430ad45e5c1b405e0ae988b5650dd717d5916c40e79d83de5e7478da0 ;;
    esac
    printf '%s  %s\n' "${checksum,,}" "${path}" | sha256sum -c --status || { netty_error 'image checksum mismatch'; return 30; }
    loaded="$(docker load --input "${path}")" || return 30
    reference="$(sed -nE 's/^Loaded image( ID)?: (.+)$/\2/p' <<< "${loaded}")"
    [[ -n "${reference}" && "${reference}" != *$'\n'* ]] || { netty_error "expected one loaded image: ${loaded}"; return 30; }
    NETTY_IMAGE="$(docker image inspect --format '{{.Id}}' "${reference}")" || return 30
    architecture="$(docker image inspect --format '{{.Architecture}}' "${NETTY_IMAGE}")" || return 30
    case "${EXPECTED_ARCH}:${architecture}" in x86_64:amd64|aarch64:arm64) ;; *) netty_error 'image architecture mismatch'; return 30 ;; esac
    printf '%s\n' "${NETTY_IMAGE}" > "${RESULTS_DIR}/container-image.txt"
}

netty_prepare_jars() {
    local checksum jar module url preset
    local lib="${PERF_WORK_DIR}/lib" checksums="${NETTY_CASE_DIR}/scripts/netty-jars.sha256"
    mkdir -- "${lib}" || return 30
    while read -r checksum jar; do
        [[ "${checksum}" =~ ^[[:xdigit:]]{64}$ ]] || return 30
        module="${jar%-${SOFTWARE_VERSION}.jar}"
        url="https://repo.maven.apache.org/maven2/io/netty/${module}/${SOFTWARE_VERSION}/${jar}"
        preset="${NETTY_PACKAGE_DIR}/jars/${jar}"
        if [[ ! -e "${preset}" ]]; then
            preset="${NETTY_PACKAGE_DIR}/${jar}"
        fi
        if [[ -e "${preset}" ]]; then
            cp -- "${preset}" "${lib}/${jar}" || return 30
        else
            netty_download "${url}" "${lib}/${jar}" || return 30
        fi
    done < "${checksums}"
    (cd "${lib}" && sha256sum --strict --check "${checksums}") || return 30
}

netty_prepare_bombardier() {
    local arch checksum filename preset binary="${PERF_WORK_DIR}/bombardier"
    case "${EXPECTED_ARCH}" in
        x86_64) arch=amd64; checksum=d3dc4a9ecec3f8bd43f8c196ad533cb4b79ca55b11fc74c3184231e00a95bc0b ;;
        aarch64) arch=arm64; checksum=258025ea4dc183bbe3f4ccc7772de1faf2c73700e9f81aa5b84e0c1799d7323c ;;
    esac
    filename="bombardier-linux-${arch}"
    preset="${NETTY_PACKAGE_DIR}/${filename}"
    if [[ -e "${preset}" ]]; then
        cp -- "${preset}" "${binary}" || return 30
    elif [[ -e "${NETTY_PACKAGE_DIR}/bombardier-2.0.2-linux-${arch}" ]]; then
        cp -- "${NETTY_PACKAGE_DIR}/bombardier-2.0.2-linux-${arch}" "${binary}" || return 30
    else
        netty_download "https://github.com/codesenberg/bombardier/releases/download/v2.0.2/${filename}" \
            "${binary}" ||
            netty_download "https://gh-proxy.test.osinfra.cn/https://github.com/codesenberg/bombardier/releases/download/v2.0.2/${filename}" \
                "${binary}" || return 30
    fi
    printf '%s  %s\n' "${checksum}" "${binary}" | sha256sum -c --status || {
        netty_error 'Bombardier SHA-256 mismatch'; return 30;
    }
    chmod u+x -- "${binary}"
}

build_netty_base() {
    local -a mounts=() dnf_options=(-y)
    local release version nofile
    [[ "${EXPECTED_ARCH}" == "$(uname -m)" ]] || { netty_error 'runner architecture mismatch'; return 30; }
    mkdir -p -- "${PERF_WORK_DIR}/home" "${PERF_WORK_DIR}/tmp" "${RESULTS_DIR}" || return 30
    log_message "build Netty ${SOFTWARE_VERSION} for ${EXPECTED_ARCH} (run ${PERF_RUN_ID})" || return 30
    docker info >/dev/null || { netty_error 'accessible Docker daemon required'; return 30; }
    if [[ -e "${NETTY_CIDFILE}" ]] || docker container inspect "${NETTY_CONTAINER}" >/dev/null 2>&1; then
        netty_error 'refusing to reuse task container or container ID file'; return 40
    fi
    log_message 'prepare and verify Netty JARs, Bombardier and openEuler image' || return 30
    netty_prepare_jars || return $?
    netty_prepare_bombardier || return $?
    netty_load_image || return $?
    if [[ -n "${PERF_PROXY:-}" ]]; then
        dnf_options+=("--setopt=proxy=${PERF_PROXY}")
        if [[ -d "${NETTY_CA_DIR}" ]]; then
            mounts+=(--mount "type=bind,source=${NETTY_CA_DIR},target=/etc/pki/ca-trust/source/anchors,readonly")
        fi
    fi
    docker create --name "${NETTY_CONTAINER}" --cidfile "${NETTY_CIDFILE}" \
        --label "boostkit.netty.run-id=${PERF_RUN_ID}" --network bridge --init \
        --ulimit nofile=65535:65535 \
        --user "$(id -u):$(id -g)" --env "HOME=${PERF_WORK_DIR}/home" --env "TMPDIR=${PERF_WORK_DIR}/tmp" \
        --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
        --mount "type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR}" \
        "${mounts[@]}" "${NETTY_IMAGE}" sleep infinity >/dev/null || return 40
    netty_check_owner || return $?
    docker start "${NETTY_CID}" >/dev/null || return 40
    log_message "build container ${NETTY_CONTAINER} (${NETTY_CID})" || return 30
    nofile="$(netty_exec sh -c 'printf "soft=%s hard=%s" "$(ulimit -Sn)" "$(ulimit -Hn)"')" || return 30
    log_message "container nofile limits: ${nofile}" || return 30
    release="$(netty_exec cat /etc/os-release)" || return 30
    grep -Eq '^ID="?openEuler"?$' <<< "${release}" &&
        grep -Eq '^VERSION=.*24\.03.*LTS-SP4' <<< "${release}" || { netty_error 'unexpected container distribution'; return 30; }
    if (("${#mounts[@]}")); then
        docker exec --user 0 "${NETTY_CID}" update-ca-trust extract || return 30
    fi
    log_message 'install OpenJDK 17 and curl in the container' || return 30
    docker exec --user 0 -e HOME=/root -e TMPDIR=/tmp "${NETTY_CID}" \
        dnf "${dnf_options[@]}" install java-17-openjdk-devel curl 2>&1 | tee "${RESULTS_DIR}/build.log" || return 30
    cp -- "${NETTY_CASE_DIR}/scripts/NettyHttpServer.java" "${PERF_WORK_DIR}/NettyHttpServer.java" || return 30
    netty_exec mkdir -- "${PERF_WORK_DIR}/classes" || return 30
    log_message 'compile the benchmark server in the container' || return 30
    netty_exec javac --release 17 -cp "${PERF_WORK_DIR}/lib/*" \
        -d "${PERF_WORK_DIR}/classes" "${PERF_WORK_DIR}/NettyHttpServer.java" 2>&1 | tee -a "${RESULTS_DIR}/build.log" || return 30
    printf '0123456789abcdef%.0s' {1..64} > "${PERF_WORK_DIR}/payload.bin" || return 30
    sha256sum -- "${PERF_WORK_DIR}/payload.bin" | cut -d ' ' -f 1 > "${RESULTS_DIR}/payload-sha256.txt" || return 30
    netty_exec "${PERF_WORK_DIR}/bombardier" --version > "${RESULTS_DIR}/bombardier-version.txt" 2>&1 || return 30
    netty_exec rpm -q --qf '%{NAME} %{VERSION}-%{RELEASE}\n' java-17-openjdk-headless \
        > "${RESULTS_DIR}/runtime-packages.txt" || return 30
    netty_exec java -cp "${PERF_WORK_DIR}/classes:${PERF_WORK_DIR}/lib/*" NettyHttpServer --version \
        > "${RESULTS_DIR}/netty-version.txt" || return 30
    version="$(cat -- "${RESULTS_DIR}/netty-version.txt")" || return 30
    [[ "${version}" == "${SOFTWARE_VERSION}" ]] || { netty_error "unexpected Netty version: ${version}"; return 30; }
    printf '%s\n' "${version}" > "${PERF_ACTUAL_VERSION_FILE}" || return 30
    log_message "verified Netty version ${version}"
}
