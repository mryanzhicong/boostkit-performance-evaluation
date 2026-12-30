#!/usr/bin/env bash

neo4j_download() {
    local url="$1" dest="$2"
    local -a proxy=()
    [[ -z "${PERF_PROXY:-}" ]] || proxy=(--proxy "${PERF_PROXY}")
    log_message "download ${url}" || return $?
    curl -fsSL --retry 3 --connect-timeout 20 --max-time 7200 "${proxy[@]}" -o "${dest}.part" "${url}" &&
        mv -- "${dest}.part" "${dest}"
}

neo4j_input() {
    local directory="$1" name="$2" url="$3" sha="$4" path="${PERF_WORK_DIR}/inputs/$2"
    if [[ -e "${directory}/${name}" ]]; then
        path="${directory}/${name}"
    else
        neo4j_download "${url}" "${path}" >&2 || return 30
    fi
    [[ -f "${path}" && -s "${path}" ]] || return 30
    printf '%s  %s\n' "${sha}" "${path}" | sha256sum -c --status || {
        neo4j_error "SHA-256 mismatch: ${name}"; return 30;
    }
    printf '%s\n' "${path}"
}

neo4j_images() {
    local db_digest driver_sha loaded reference archive="openEuler-docker.${EXPECTED_ARCH}.tar.xz"
    case "${EXPECTED_ARCH}" in
        x86_64)
            DOCKER_ARCH=amd64
            DB_IMAGE=sha256:0078ab4e9e4976ab06453f01b57d4975e5224528b6f5c2d414f871d5d1fa6fc6
            db_digest=sha256:4e263576afd9694d54d411b3d9dbd1ad11a6627cae25a63ede20566b5813f5b0
            driver_sha=4ef566402b9da32bf156b18bfc95f8ac14eb956bc940237fcc9d46aaf4955c34
            ;;
        aarch64)
            DOCKER_ARCH=arm64
            DB_IMAGE=sha256:05e408e84f33921d1ce862ec3ceacdb33b9591c4856863f287b082c406d01d9d
            db_digest=sha256:b133c2a9b52e6272811aa4f44355dea41c204fb8eccd166fb36fbaab0688226e
            driver_sha=d503890430ad45e5c1b405e0ae988b5650dd717d5916c40e79d83de5e7478da0
            ;;
    esac
    local db_archive="${NEO4J_PACKAGE_DIR}/neo4j-4.4.24-community.${EXPECTED_ARCH}.tar"
    if ! docker image inspect "${DB_IMAGE}" >/dev/null 2>&1; then
        if [[ -f "${db_archive}" ]]; then
            docker load --input "${db_archive}" || return 30
        else
            if ! docker pull "docker.io/library/neo4j@${db_digest}"; then
                log_message 'WARNING: docker.io pull failed; retrying via docker.1ms.run'
                docker pull "docker.1ms.run/library/neo4j@${db_digest}" || return 30
            fi
        fi
    fi
    [[ "$(docker image inspect --format '{{.Architecture}}' "${DB_IMAGE}")" == "${DOCKER_ARCH}" ]] || return 30
    local driver_archive
    driver_archive="$(neo4j_input "${NEO4J_IMAGE_DIR}" "${archive}" \
        "https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/${EXPECTED_ARCH}/${archive}" "${driver_sha}")" || return $?
    loaded="$(docker load --input "${driver_archive}")" || return 30
    reference="$(sed -nE 's/^Loaded image( ID)?: (.+)$/\2/p' <<< "${loaded}")"
    [[ -n "${reference}" && "${reference}" != *$'\n'* ]] || return 30
    DRIVER_IMAGE="$(docker image inspect --format '{{.Id}}' "${reference}")" || return 30
    [[ "$(docker image inspect --format '{{.Architecture}}' "${DRIVER_IMAGE}")" == "${DOCKER_ARCH}" ]] || return 30
    printf 'database=%s\ndriver=%s\n' "${DB_IMAGE}" "${DRIVER_IMAGE}" > "${RESULTS_DIR}/container-images.txt"
}

neo4j_containers() {
    local -a common=(--init --network "${NEO4J_NETWORK}" --user "$(id -u):$(id -g)"
        --label "boostkit.neo4j.run-id=${PERF_RUN_ID}" --ulimit nofile=1048576:1048576
        --volume "${PERF_WORK_DIR}:${PERF_WORK_DIR}:z" --volume "${RESULTS_DIR}:${RESULTS_DIR}:z"
        --env "HOME=${PERF_WORK_DIR}/home" --env "TMPDIR=${PERF_WORK_DIR}/tmp"
        --entrypoint /bin/bash)
    local -a cert=()
    if [[ -n "${PERF_PROXY:-}" && -d "${NEO4J_CA_DIR}" ]]; then
        cert+=(--volume "${NEO4J_CA_DIR}:/etc/pki/ca-trust/source/anchors:ro")
    fi
    docker network create --label "boostkit.neo4j.run-id=${PERF_RUN_ID}" "${NEO4J_NETWORK}" \
        > "${PERF_WORK_DIR}/network.id" || return 40
    docker create "${common[@]}" --name "${NEO4J_DB}" --network-alias neo4j-db \
        --cidfile "${PERF_WORK_DIR}/db.cid" --env "NEO4J_CONF=${NEO4J_CONF}" \
        --env NEO4J_SHUTDOWN_TIMEOUT=45 \
        --volume "${NEO4J_LIVE}:/data:z" --volume "${PERF_WORK_DIR}/converted:/import:z" \
        --volume "${PERF_WORK_DIR}/db-logs:/logs:z" "${DB_IMAGE}" -c 'exec sleep infinity' >/dev/null || return 40
    docker create "${common[@]}" "${cert[@]}" --name "${NEO4J_DRIVER}" \
        --cidfile "${PERF_WORK_DIR}/driver.cid" "${DRIVER_IMAGE}" -c 'exec sleep infinity' >/dev/null || return 40
    NEO4J_DB_ID="$(neo4j_container_id db)" && NEO4J_DRIVER_ID="$(neo4j_container_id driver)" || return $?
    docker start "${NEO4J_DB_ID}" "${NEO4J_DRIVER_ID}" >/dev/null || return 40
    local release
    release="$(driver_exec cat /etc/os-release)" || return 30
    grep -Eq '^ID="?openEuler"?$' <<< "${release}" &&
        grep -Eq '^VERSION=.*24\.03.*LTS-SP4' <<< "${release}" || return 30
}

neo4j_build_driver() {
    local jdk_arch jdk_sha jdk_file driver_file impls_file
    local -a dnf_options=(-y) maven_options=(-B "-Dmaven.repo.local=${PERF_WORK_DIR}/maven")
    local -a java_tls=()
    case "${EXPECTED_ARCH}" in
        x86_64) jdk_arch=x64; jdk_sha=e9d21cb19f036b5a86e88908547c60907c3f72b31a6f654200421fe42cdc5b4e ;;
        aarch64) jdk_arch=aarch64; jdk_sha=4f82619046463680df65478631748304d9cdc41594ee2d7965116129f3b5dcdf ;;
    esac
    local jdk_archive="bisheng-jdk-8u482-b13-linux-${jdk_arch}.tar.gz"
    jdk_file="$(neo4j_input "${NEO4J_PACKAGE_DIR}" "${jdk_archive}" \
        "https://repo.huaweicloud.com/kunpeng/archive/compiler/bisheng_jdk/${jdk_archive}" "${jdk_sha}")" || return $?
    driver_file="$(neo4j_input "${NEO4J_PACKAGE_DIR}" "ldbc_snb_interactive_v1_driver-${DRIVER_COMMIT}.tar.gz" \
        "https://codeload.github.com/ldbc/ldbc_snb_interactive_v1_driver/tar.gz/${DRIVER_COMMIT}" \
        81f9474a237107ccea06f615774cc251fea49c314842d8861213be0e3b4016eb)" || return $?
    impls_file="$(neo4j_input "${NEO4J_PACKAGE_DIR}" "ldbc_snb_interactive_v1_impls-${IMPLS_COMMIT}.tar.gz" \
        "https://codeload.github.com/ldbc/ldbc_snb_interactive_v1_impls/tar.gz/${IMPLS_COMMIT}" \
        96f35ef4014c80fc5b3391a7bb15c73b6a1da0c7f5f6d036dfe067bf0151c29f)" || return $?
    # Make verified presets visible inside the Driver without mounting a shared input tree writable.
    local file source_path
    for file in jdk_file driver_file impls_file; do
        source_path="${!file}"
        if [[ "${source_path}" != "${PERF_WORK_DIR}/inputs/"* ]]; then
            cp -- "${source_path}" "${PERF_WORK_DIR}/inputs/" || return 30
            printf -v "${file}" '%s/inputs/%s' "${PERF_WORK_DIR}" "${source_path##*/}"
        fi
    done
    if [[ -n "${PERF_PROXY:-}" ]]; then
        dnf_options+=("--setopt=proxy=${PERF_PROXY}")
        python3 "${CASE_DIR}/scripts/prepare.py" maven-settings "${PERF_WORK_DIR}/private/maven.xml" || return 30
        maven_options+=(-s "${PERF_WORK_DIR}/private/maven.xml")
        if [[ -d "${NEO4J_CA_DIR}" ]]; then
            docker exec --user 0 -e HOME=/root "${NEO4J_DRIVER_ID}" update-ca-trust extract || return 30
            java_tls=("MAVEN_OPTS=-Djavax.net.ssl.trustStore=/etc/pki/ca-trust/extracted/java/cacerts")
        fi
    fi
    docker exec --user 0 -e HOME=/root -e TMPDIR=/tmp "${NEO4J_DRIVER_ID}" \
        dnf "${dnf_options[@]}" install maven curl tar gzip coreutils zstd 2>&1 | tee -a "${RESULTS_DIR}/build.log" || return 30
    driver_exec tar -xzf "${jdk_file}" -C "${PERF_WORK_DIR}" || return 30
    driver_exec mkdir -- "${PERF_WORK_DIR}/driver" "${PERF_WORK_DIR}/impls" || return 30
    driver_exec tar -xzf "${driver_file}" --strip-components=1 -C "${PERF_WORK_DIR}/driver" || return 30
    driver_exec tar -xzf "${impls_file}" --strip-components=1 -C "${PERF_WORK_DIR}/impls" || return 30
    driver_exec "${NEO4J_JDK}/bin/java" -version > "${RESULTS_DIR}/driver-java-version.txt" 2>&1 || return 30
    grep -Fq '1.8.0_482' "${RESULTS_DIR}/driver-java-version.txt" || return 30
    driver_exec env "JAVA_HOME=${NEO4J_JDK}" "${java_tls[@]}" \
        mvn "${maven_options[@]}" -f "${PERF_WORK_DIR}/driver/pom.xml" clean install -DskipTests \
        2>&1 | tee -a "${RESULTS_DIR}/build.log" || return 30
    driver_exec env "JAVA_HOME=${NEO4J_JDK}" "${java_tls[@]}" \
        mvn "${maven_options[@]}" -f "${PERF_WORK_DIR}/impls/pom.xml" -Pcypher clean package -DskipTests \
        2>&1 | tee -a "${RESULTS_DIR}/build.log" || return 30
    [[ -s "${CYPHER}/target/cypher-1.2.0-SNAPSHOT.jar" ]] || return 30
    printf 'driver=%s\ncypher=%s\n' "${DRIVER_COMMIT}" "${IMPLS_COMMIT}" > "${RESULTS_DIR}/ldbc-commits.txt"
}

neo4j_import_sf10() {
    local key name subdir sha input
    while read -r key name subdir sha; do
        input="$(neo4j_input "${NEO4J_DATASET_DIR}" "${name}" "https://datasets.ldbcouncil.org/${subdir}/${name}" "${sha}")" || return $?
        mkdir -- "${PERF_WORK_DIR}/${key}" || return 30
        # Stream verified archives from the Runner, avoiding another multi-GiB copy of offline datasets.
        docker exec -i "${NEO4J_DRIVER_ID}" tar --no-same-owner --zstd -xf - -C "${PERF_WORK_DIR}/${key}" \
            < "${input}" >> "${RESULTS_DIR}/build.log" 2>&1 || return 30
    done < "${CASE_DIR}/scripts/sf10-inputs.txt"
    [[ -d "${PERF_WORK_DIR}/updates/social_network-sf10-numpart-1" &&
       -d "${PERF_WORK_DIR}/parameters/substitution_parameters-sf10" ]] || return 30
    driver_exec env \
        "NEO4J_VANILLA_CSV_DIR=${PERF_WORK_DIR}/raw/social_network-sf10-CsvComposite-LongDateFormatter" \
        "NEO4J_CONVERTED_CSV_DIR=${PERF_WORK_DIR}/converted" \
        bash "${CYPHER}/scripts/convert-csvs.sh" 2>&1 | tee -a "${RESULTS_DIR}/build.log" || return 30
    python3 "${CASE_DIR}/scripts/prepare.py" import-args "${CYPHER}/scripts/import-to-neo4j.sh" \
        > "${PERF_WORK_DIR}/import.args" || return 30
    local -a import_args
    mapfile -t import_args < "${PERF_WORK_DIR}/import.args"
    db_exec neo4j-admin import "${import_args[@]}" 2>&1 | tee -a "${RESULTS_DIR}/build.log" || return 30
}

build_neo4j_base() {
    [[ "${EXPECTED_ARCH}" == "$(uname -m)" ]] || return 30
    docker info >/dev/null || return 30
    mkdir -p -- "${PERF_WORK_DIR}/"{inputs,home,tmp,conf,converted,db-data,db-logs,db-run} "${RESULTS_DIR}" || return 30
    mkdir -m 700 -- "${PERF_WORK_DIR}/private" || return 30
    python3 "${CASE_DIR}/scripts/prepare.py" topology > "${RESULTS_DIR}/cpu-layout.json" || return 30
    python3 "${CASE_DIR}/scripts/prepare.py" password "${PERF_WORK_DIR}/private/password" || return 30
    : > "${RESULTS_DIR}/build.log"
    neo4j_images || return $?
    neo4j_containers || return $?
    db_exec sh -c 'cat "${NEO4J_HOME}/conf/neo4j.conf"' |
        sed -E '/^[[:space:]]*dbms\.(directories\.(data|logs|run|import)|memory\.(heap\.(initial_size|max_size)|pagecache\.size)|default_listen_address|connector\.(bolt\.(listen_address|advertised_address)|http\.listen_address|https\.enabled))[[:space:]]*=/d' \
        > "${NEO4J_CONF}/base.conf" || return 30
    cat >> "${NEO4J_CONF}/base.conf" <<CONF
dbms.directories.data=/data
dbms.directories.logs=/logs
dbms.directories.import=/import
dbms.directories.run=${PERF_WORK_DIR}/db-run
CONF
    cp -- "${NEO4J_CONF}/base.conf" "${NEO4J_CONF}/neo4j.conf" || return 30
    log_message 'build LDBC Driver and Cypher adapter' || return 30
    neo4j_build_driver || return $?
    log_message 'prepare and import official SF10 data' || return 30
    neo4j_import_sf10 || return $?
    local version
    version="$(db_exec neo4j --version)" || return 30
    version="${version#neo4j }"
    [[ "${version}" = "${SOFTWARE_VERSION}" ]] || { neo4j_error "unexpected version: ${version}"; return 30; }
    printf '%s\n' "${version}" > "${PERF_ACTUAL_VERSION_FILE}" || return 30
    db_exec java -version > "${RESULTS_DIR}/neo4j-java-version.txt" 2>&1 || return 30
    grep -Fq 'Temurin-11.0.20+8' "${RESULTS_DIR}/neo4j-java-version.txt" || return 30
}
