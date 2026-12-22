#!/usr/bin/env bash

nebulagraph_input() {
    local directory="$1" name="$2" url="$3" sha="$4" path="${PERF_WORK_DIR}/inputs/$2"
    local -a proxy=()
    if [[ -e "${directory}/${name}" ]]; then
        path="${directory}/${name}"
    else
        [[ -z "${PERF_PROXY:-}" ]] || proxy=(--proxy "${PERF_PROXY}")
        log_message "download ${url}" >&2 || return 30
        curl -fsSL --retry 3 --connect-timeout 20 --max-time 7200 "${proxy[@]}" -o "${path}.part" "${url}" &&
            mv -- "${path}.part" "${path}" || return 30
    fi
    [[ -f "${path}" && -s "${path}" ]] &&
        printf '%s  %s\n' "${sha}" "${path}" | sha256sum -c --status || {
        nebulagraph_error "SHA-256 mismatch or missing input: ${name}"; return 30;
    }
    printf '%s\n' "${path}"
}

nebulagraph_copy_input() {
    local path
    path="$(nebulagraph_input "$@")" || return $?
    if [[ "${path}" != "${PERF_WORK_DIR}/inputs/"* ]]; then
        cp -- "${path}" "${PERF_WORK_DIR}/inputs/" || return 30
    fi
    printf '%s/inputs/%s\n' "${PERF_WORK_DIR}" "${path##*/}"
}

nebulagraph_images() {
    local arch role digest config archive driver_archive driver_sha output reference registry pulled
    declare -gA NEBULA_IMAGES=()
    case "${EXPECTED_ARCH}" in
        x86_64)
            NEBULA_OCI_ARCH=amd64
            driver_sha=4ef566402b9da32bf156b18bfc95f8ac14eb956bc940237fcc9d46aaf4955c34
            ;;
        aarch64)
            NEBULA_OCI_ARCH=arm64
            driver_sha=d503890430ad45e5c1b405e0ae988b5650dd717d5916c40e79d83de5e7478da0
            ;;
    esac
    while read -r arch role digest config; do
        [[ "${arch}" == "${EXPECTED_ARCH}" ]] || continue
        archive="${NEBULA_PACKAGE_DIR}/nebula-${role}-v3.8.0.${arch}.tar"
        if ! docker image inspect "${config}" >/dev/null 2>&1; then
            if [[ -f "${archive}" ]]; then
                docker load --input "${archive}" || return 30
            else
                pulled=0
                for registry in docker.io docker.1ms.run docker.m.daocloud.io; do
                    if docker pull --platform "linux/${NEBULA_OCI_ARCH}" "${registry}/vesoft/nebula-${role}@${digest}"; then
                        pulled=1
                        break
                    fi
                    log_message "WARNING: ${registry} pull failed for nebula-${role}; trying next registry"
                done
                [[ "${pulled}" -eq 1 ]] || return 30
            fi
        fi
        [[ "$(docker image inspect --format '{{.Architecture}}' "${config}")" == "${NEBULA_OCI_ARCH}" ]] || return 30
        NEBULA_IMAGES["${role}"]="${config}"
        printf '%s=%s (%s)\n' "${role}" "${config}" "${digest}" >> "${RESULTS_DIR}/container-images.txt"
    done < "${CASE_DIR}/scripts/images.txt"

    archive="openEuler-docker.${EXPECTED_ARCH}.tar.xz"
    driver_archive="$(nebulagraph_input "${NEBULA_IMAGE_DIR}" "${archive}" \
        "https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/${EXPECTED_ARCH}/${archive}" "${driver_sha}")" || return $?
    output="$(docker load --input "${driver_archive}")" || return 30
    reference="$(sed -nE 's/^Loaded image( ID)?: (.+)$/\2/p' <<< "${output}")"
    [[ -n "${reference}" && "${reference}" != *$'\n'* ]] || return 30
    NEBULA_DRIVER_IMAGE="$(docker image inspect --format '{{.Id}}' "${reference}")" || return 30
    [[ "$(docker image inspect --format '{{.Architecture}}' "${NEBULA_DRIVER_IMAGE}")" == "${NEBULA_OCI_ARCH}" ]] || return 30
    printf 'driver=%s\n' "${NEBULA_DRIVER_IMAGE}" >> "${RESULTS_DIR}/container-images.txt"
}

nebulagraph_containers() {
    local -a common=(--init --network "${NEBULA_NETWORK}" --user "$(id -u):$(id -g)"
        --label "boostkit.nebulagraph.run-id=${PERF_RUN_ID}" --ulimit nofile=1048576:1048576
        --volume "${PERF_WORK_DIR}:${PERF_WORK_DIR}:z" --volume "${RESULTS_DIR}:${RESULTS_DIR}:z"
        --env "HOME=${PERF_WORK_DIR}/home" --env "TMPDIR=${PERF_WORK_DIR}/tmp"
        --entrypoint /bin/bash)
    local -a cert=()
    if [[ -n "${PERF_PROXY:-}" && -d "${NEBULA_CA_DIR}" ]]; then
        cert+=(--volume "${NEBULA_CA_DIR}:/etc/pki/ca-trust/source/anchors:ro")
    fi
    docker network create --label "boostkit.nebulagraph.run-id=${PERF_RUN_ID}" "${NEBULA_NETWORK}" \
        > "${PERF_WORK_DIR}/network.id" || return 40
    docker create "${common[@]}" --name "${NEBULA_DB}" --network-alias nebula-db \
        --cidfile "${PERF_WORK_DIR}/db.cid" "${NEBULA_IMAGES[graphd]}" -c 'exec sleep infinity' >/dev/null || return 40
    docker create "${common[@]}" "${cert[@]}" --name "${NEBULA_DRIVER}" \
        --cidfile "${PERF_WORK_DIR}/driver.cid" --volume "${CASE_DIR}:${CASE_DIR}:ro" \
        "${NEBULA_DRIVER_IMAGE}" -c 'exec sleep infinity' >/dev/null || return 40
    NEBULA_DB_ID="$(nebulagraph_container_id db)" && NEBULA_DRIVER_ID="$(nebulagraph_container_id driver)" || return $?
    docker start "${NEBULA_DB_ID}" "${NEBULA_DRIVER_ID}" >/dev/null || return 40
    local release
    release="$(driver_exec cat /etc/os-release)" || return 30
    grep -Eq '^ID="?openEuler"?$' <<< "${release}" &&
        grep -Eq '^VERSION=.*24\.03.*LTS-SP4' <<< "${release}" || return 30
}

nebulagraph_server_binaries() {
    local role release expected
    for role in metad storaged; do
        # Read the official binaries and default flags once during build. All
        # three daemons then share the same runtime container and CPU/memory limit.
        docker run --rm --network none --user "$(id -u):$(id -g)" --entrypoint /bin/cat "${NEBULA_IMAGES[${role}]}" \
            "/usr/local/nebula/bin/nebula-${role}" > "${PERF_WORK_DIR}/bin/nebula-${role}" || return 30
        chmod 0755 "${PERF_WORK_DIR}/bin/nebula-${role}" || return 30
        docker run --rm --network none --user "$(id -u):$(id -g)" --entrypoint /bin/cat "${NEBULA_IMAGES[${role}]}" \
            "/usr/local/nebula/etc/nebula-${role}.conf" > "${PERF_WORK_DIR}/conf/nebula-${role}.conf" || return 30
    done
    db_exec cat /usr/local/nebula/etc/nebula-graphd.conf > "${PERF_WORK_DIR}/conf/nebula-graphd.conf" || return 30
    for role in graphd metad storaged; do
        expected="${PERF_WORK_DIR}/bin/nebula-${role}"
        [[ "${role}" != graphd ]] || expected=/usr/local/nebula/bin/nebula-graphd
        release="$(db_exec "${expected}" --version 2>&1)" || return 30
        printf '%s\n' "${release}" > "${RESULTS_DIR}/${role}-version.txt" || return 30
        grep -Eq 'version 3\.8\.0([,[:space:]]|$)' <<< "${release}" || { nebulagraph_error "unexpected ${role} version"; return 30; }
    done
    sed -nE 's/^nebula-graphd version ([0-9.]+),.*/\1/p' "${RESULTS_DIR}/graphd-version.txt" > "${PERF_ACTUAL_VERSION_FILE}" || return 30
    [[ "$(< "${PERF_ACTUAL_VERSION_FILE}")" == "${SOFTWARE_VERSION}" ]] || return 30
}

nebulagraph_driver_tools() {
    local console importer console_sha importer_sha
    case "${EXPECTED_ARCH}" in
        x86_64)
            console_sha=8beb952e0b9a0e6bd47479d57680550dc36a4046c58fc5e28f74da3df4c4dfd1
            importer_sha=c8de81ef866375167552e368ee138362e0563621ef6057f7fb721dfa7957345e
            ;;
        aarch64)
            console_sha=e826c070176c5581c937c8361f43b0af1c878abe9f2f3fd5f730d9f4b40342cd
            importer_sha=e457772a735f5c4fddef6e28e9ea6bb30fd388d74545cd6eec02e0a6b133ce6b
            ;;
    esac
    console="nebula-console-linux-${NEBULA_OCI_ARCH}-v3.8.0"
    importer="nebula-importer-linux-${NEBULA_OCI_ARCH}-v3.2.0"
    console="$(nebulagraph_input "${NEBULA_PACKAGE_DIR}" "${console}" \
        "https://github.com/vesoft-inc/nebula-console/releases/download/v3.8.0/${console}" "${console_sha}")" || return $?
    importer="$(nebulagraph_input "${NEBULA_PACKAGE_DIR}" "${importer}" \
        "https://github.com/vesoft-inc/nebula-importer/releases/download/v3.2.0/${importer}" "${importer_sha}")" || return $?
    install -m 0755 -- "${console}" "${PERF_WORK_DIR}/bin/nebula-console" || return 30
    install -m 0755 -- "${importer}" "${PERF_WORK_DIR}/bin/nebula-importer" || return 30
}

nebulagraph_build_driver() {
    local jdk_arch jdk_sha jdk_file driver_file connector_file
    local -a dnf_options=(-y) maven_options=(-B "-Dmaven.repo.local=${PERF_WORK_DIR}/maven") java_tls=()
    case "${EXPECTED_ARCH}" in
        x86_64) jdk_arch=x64; jdk_sha=e9d21cb19f036b5a86e88908547c60907c3f72b31a6f654200421fe42cdc5b4e ;;
        aarch64) jdk_arch=aarch64; jdk_sha=4f82619046463680df65478631748304d9cdc41594ee2d7965116129f3b5dcdf ;;
    esac
    local jdk_archive="bisheng-jdk-8u482-b13-linux-${jdk_arch}.tar.gz"
    jdk_file="$(nebulagraph_copy_input "${NEBULA_LDBC_DIR}" "${jdk_archive}" \
        "https://repo.huaweicloud.com/kunpeng/archive/compiler/bisheng_jdk/${jdk_archive}" "${jdk_sha}")" || return $?
    driver_file="$(nebulagraph_copy_input "${NEBULA_LDBC_DIR}" "ldbc_snb_interactive_v1_driver-${DRIVER_COMMIT}.tar.gz" \
        "https://codeload.github.com/ldbc/ldbc_snb_interactive_v1_driver/tar.gz/${DRIVER_COMMIT}" \
        81f9474a237107ccea06f615774cc251fea49c314842d8861213be0e3b4016eb)" || return $?
    connector_file="$(nebulagraph_copy_input "${NEBULA_PACKAGE_DIR}" "ldbc_snb_interactive_implementations-${IMPLS_COMMIT}.tar.gz" \
        "https://codeload.github.com/vesoft-inc/ldbc_snb_interactive_implementations/tar.gz/${IMPLS_COMMIT}" \
        6b352cb7660dc2171abe6b13b66b707601a69512a78cff2ff014c32d00585e36)" || return $?
    if [[ -n "${PERF_PROXY:-}" ]]; then
        dnf_options+=("--setopt=proxy=${PERF_PROXY}")
        python3 "${CASE_DIR}/scripts/prepare.py" maven-settings "${PERF_WORK_DIR}/private/maven.xml" || return 30
        maven_options+=(-s "${PERF_WORK_DIR}/private/maven.xml")
        if [[ -d "${NEBULA_CA_DIR}" ]]; then
            docker exec --user 0 -e HOME=/root "${NEBULA_DRIVER_ID}" update-ca-trust extract || return 30
            java_tls=("MAVEN_OPTS=-Djavax.net.ssl.trustStore=/etc/pki/ca-trust/extracted/java/cacerts")
        fi
    fi
    docker exec --user 0 -e HOME=/root -e TMPDIR=/tmp "${NEBULA_DRIVER_ID}" \
        dnf "${dnf_options[@]}" install maven python3 tar gzip coreutils zstd 2>&1 | tee -a "${RESULTS_DIR}/build.log" || return 30
    driver_exec tar -xzf "${jdk_file}" -C "${PERF_WORK_DIR}" || return 30
    driver_exec mkdir -- "${PERF_WORK_DIR}/driver" "${PERF_WORK_DIR}/impls" || return 30
    driver_exec tar -xzf "${driver_file}" --strip-components=1 -C "${PERF_WORK_DIR}/driver" || return 30
    driver_exec tar -xzf "${connector_file}" --strip-components=1 -C "${PERF_WORK_DIR}/impls" || return 30
    driver_exec python3 "${CASE_DIR}/scripts/patch_connector.py" "${PERF_WORK_DIR}/impls" || return 30
    driver_exec "${NEBULA_JDK}/bin/java" -version > "${RESULTS_DIR}/driver-java-version.txt" 2>&1 || return 30
    grep -Fq '1.8.0_482' "${RESULTS_DIR}/driver-java-version.txt" || return 30
    driver_exec env "JAVA_HOME=${NEBULA_JDK}" "${java_tls[@]}" \
        mvn "${maven_options[@]}" -f "${PERF_WORK_DIR}/driver/pom.xml" clean install -DskipTests \
        2>&1 | tee -a "${RESULTS_DIR}/build.log" || return 30
    driver_exec env "JAVA_HOME=${NEBULA_JDK}" "${java_tls[@]}" \
        mvn "${maven_options[@]}" -f "${PERF_WORK_DIR}/impls/pom.xml" -Pnebula clean package -DskipTests \
        2>&1 | tee -a "${RESULTS_DIR}/build.log" || return 30
    [[ -s "${CONNECTOR}/target/nebula-1.0.0.jar" ]] || return 30
    printf 'driver=%s\nconnector=%s\n' "${DRIVER_COMMIT}" "${IMPLS_COMMIT}" > "${RESULTS_DIR}/ldbc-commits.txt"
}

nebulagraph_prepare_sf10() {
    local key name subdir sha input
    while read -r key name subdir sha; do
        input="$(nebulagraph_input "${NEBULA_DATASET_DIR}" "${name}" "https://datasets.ldbcouncil.org/${subdir}/${name}" "${sha}")" || return $?
        mkdir -- "${PERF_WORK_DIR}/${key}" || return 30
        docker exec -i "${NEBULA_DRIVER_ID}" tar --no-same-owner --zstd -xf - -C "${PERF_WORK_DIR}/${key}" \
            < "${input}" >> "${RESULTS_DIR}/build.log" 2>&1 || return 30
    done < "${CASE_DIR}/scripts/sf10-inputs.txt"
    [[ -d "${PERF_WORK_DIR}/updates/social_network-sf10-numpart-1" &&
       -d "${PERF_WORK_DIR}/parameters/substitution_parameters-sf10" ]] || return 30
    driver_exec python3 "${CASE_DIR}/scripts/prepare_import.py" prepare \
        "${PERF_WORK_DIR}/raw/social_network-sf10-CsvComposite-LongDateFormatter" "${PERF_WORK_DIR}/converted" \
        "${CONNECTOR}/scripts/importer_template.yaml" "${PERF_WORK_DIR}/private/import.yaml" \
        "${PERF_WORK_DIR}/private/password" || return 30
}

build_nebulagraph_base() {
    [[ "${EXPECTED_ARCH}" == "$(uname -m)" ]] || return 30
    docker info >/dev/null || return 30
    mkdir -p -- "${PERF_WORK_DIR}/"{inputs,home,tmp,bin,conf,db-data,db-logs,db-run,import-errors} "${RESULTS_DIR}" || return 30
    mkdir -m 700 -- "${PERF_WORK_DIR}/private" || return 30
    python3 "${CASE_DIR}/scripts/prepare.py" topology > "${RESULTS_DIR}/cpu-layout.json" || return 30
    python3 "${CASE_DIR}/scripts/prepare.py" password "${PERF_WORK_DIR}/private/password" || return 30
    : > "${RESULTS_DIR}/build.log"
    nebulagraph_images && nebulagraph_containers || return $?
    nebulagraph_server_binaries && nebulagraph_driver_tools || return $?
    log_message 'build the official LDBC Driver and NebulaGraph connector' || return 30
    nebulagraph_build_driver || return $?
    log_message 'prepare official SF10 data' || return 30
    nebulagraph_prepare_sf10
}
