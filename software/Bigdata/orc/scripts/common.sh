#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOFTWARE_NAME="orc"
SOFTWARE_VERSION="${SOFTWARE_VERSION:-2.3.1}"
EXPECTED_ARCH="${EXPECTED_ARCH:-$(uname -m)}"
PERF_VARIANT="${PERF_VARIANT:-base}"
PERF_RUN_ID="${PERF_RUN_ID:-}"
RESULTS_DIR="${RESULTS_DIR:-}"
PERF_WORK_DIR="${PERF_WORK_DIR:-}"
PERF_ACTUAL_VERSION_FILE="${PERF_ACTUAL_VERSION_FILE:-}"

# Unmodified upstream apache/orc at the pinned tag; the benchmark uber jar is
# built by the upstream maven wrapper with -Pbenchmark.
OR_REPO_URL="${OR_REPO_URL:-https://github.com/apache/orc.git}"
OR_REPO_FALLBACK_URLS=(
    "https://gh-proxy.test.osinfra.cn/https://github.com/apache/orc.git"
    "https://gh-proxy.com/https://github.com/apache/orc.git"
)
OR_REPO_CLONE_TIMEOUT="${OR_REPO_CLONE_TIMEOUT:-180}"
OR_TAG="v${SOFTWARE_VERSION}"
OR_OFFLINE_DIR="${OR_OFFLINE_DIR:-/home/runner/software/orc}"
OR_BUILD_JOBS="${OR_ORC_JOBS:-4}"

# One upstream bench/core command per scenario.  write_* runs `generate`
# (rewrites the data files each repetition); scan_* runs `scan` (full read of
# the generated files).  The synthetic sales dataset has a fixed row count.
OR_SCENARIOS=(write_orc write_parquet write_json write_avro scan_orc scan_parquet scan_json scan_avro)
OR_DATA_ROWS="${OR_DATA_ROWS:-2000000}"

# json does not support zstd upstream, so it uses snappy; everything else zstd.
OR_COMP_zstd="zstd"
OR_COMP_json="snappy"

OR_REPS="${PERF_REPS:-5}"
OR_WARMUP_REPS="${OR_WARMUP_REPS:-1}"
OR_TIMEOUT_SECONDS="${OR_TIMEOUT_SECONDS:-1800}"

OR_SOURCE_DIR=""
OR_UBER_JAR=""
OR_DATA_DIR=""
RUNS_DIR=""
LOG_DIR=""
STANDALONE_OWNS_WORK_DIR="${STANDALONE_OWNS_WORK_DIR:-0}"
STANDALONE_KEEP_WORK_DIR="${STANDALONE_KEEP_WORK_DIR:-0}"
STANDALONE_STOP_DONE="${STANDALONE_STOP_DONE:-0}"
STANDALONE_CLEANUP_DONE="${STANDALONE_CLEANUP_DONE:-0}"

log_message() {
    printf '[orc] [%s] %s\n' "$(TZ=UTC-8 date '+%F %T')" "$*"
}

normalize_architecture() {
    case "${1,,}" in
        x86_64|amd64) printf 'x86_64\n' ;;
        aarch64|arm64) printf 'aarch64\n' ;;
        *) printf '%s\n' "${1,,}" ;;
    esac
}

validate_variant() {
    case "${PERF_VARIANT}" in
        base|optimized) ;;
        *) log_message "ERROR: invalid build variant: ${PERF_VARIANT}"; return 10 ;;
    esac
}

configure_runtime_paths() {
    validate_variant || return $?
    if [[ -z "${PERF_RUN_ID}" ]]; then
        PERF_RUN_ID="local-$(date -u '+%Y%m%dT%H%M%SZ')-$$"
    fi
    [[ "${PERF_RUN_ID}" =~ ^[A-Za-z0-9._-]+$ ]] || {
        log_message "ERROR: PERF_RUN_ID contains unsafe characters: ${PERF_RUN_ID}"
        return 10
    }
    if [[ -z "${RESULTS_DIR}" ]]; then
        if [[ "${PERF_VARIANT}" == optimized ]]; then
            RESULTS_DIR="${SCRIPT_DIR}/results/${SOFTWARE_VERSION}/optimized/${PERF_RUN_ID}"
        else
            RESULTS_DIR="${SCRIPT_DIR}/results/${SOFTWARE_VERSION}/${PERF_RUN_ID}"
        fi
    elif [[ "${RESULTS_DIR}" != /* ]]; then
        RESULTS_DIR="$(pwd -P)/${RESULTS_DIR}"
    fi
    if [[ -z "${PERF_WORK_DIR}" ]]; then
        PERF_WORK_DIR="/home/runner/boostkit-perf/orc/local-${PERF_RUN_ID}"
        STANDALONE_OWNS_WORK_DIR=1
    fi
    TMPDIR="${PERF_WORK_DIR}/tmp"
    if [[ -z "${PERF_ACTUAL_VERSION_FILE}" ]]; then
        PERF_ACTUAL_VERSION_FILE="${RESULTS_DIR}/actual-version.txt"
    fi
    OR_SOURCE_DIR="${PERF_WORK_DIR}/src/orc"
    OR_DATA_DIR="${PERF_WORK_DIR}/data"
    RUNS_DIR="${RESULTS_DIR}/runs"
    LOG_DIR="${RESULTS_DIR}/logs"
    OR_UBER_JAR_FILE="${RESULTS_DIR}/orc-uber-jar.path"
    if [[ -z "${OR_UBER_JAR}" && -s "${OR_UBER_JAR_FILE}" ]]; then
        OR_UBER_JAR="$(cat -- "${OR_UBER_JAR_FILE}")"
    fi
    export SOFTWARE_VERSION EXPECTED_ARCH PERF_VARIANT PERF_RUN_ID RESULTS_DIR PERF_WORK_DIR
    export PERF_ACTUAL_VERSION_FILE TMPDIR OR_REPS OR_UBER_JAR
}

initialize_runtime() {
    configure_runtime_paths
    mkdir -p "${RESULTS_DIR}" "${PERF_WORK_DIR}" "${RUNS_DIR}" "${LOG_DIR}" \
        "${PERF_WORK_DIR}/src" "${OR_DATA_DIR}" "${TMPDIR}"
}

scenario_command() {
    # Prints the upstream bench/core subcommand for one scenario.
    local kind="${1%%_*}" format="${1##*_}" compress
    compress="${OR_COMP_json}"
    if [[ "${format}" != json ]]; then
        compress="${OR_COMP_zstd}"
    fi
    case "${kind}" in
        write) printf 'generate %s -d sales -s %s -c %s -f %s\n' "${OR_DATA_DIR}" "${OR_DATA_ROWS}" "${compress}" "${format}" ;;
        scan) printf 'scan %s -d sales -c %s -f %s\n' "${OR_DATA_DIR}" "${compress}" "${format}" ;;
        *) return 1 ;;
    esac
}

scenario_rows() {
    printf '%s\n' "${OR_DATA_ROWS}"
}

# >>> container-runtime:begin
# ==============================================================================
# Private openEuler container runtime
# ==============================================================================
# Every stage of this case runs inside a per-run openEuler 24.03 LTS SP4
# container.  The host keeps only Docker, download/verification tooling, the
# framework and the strict result parser; the maven build, the measured process
# tree and cleanup happen inside the container.  The contract mirrors
# software/HPC/pi, software/Bigdata/rabbitmq and software/Database/mysql.
#
# Generated by adaptation/scripts/add-container-block.py -- do not hand edit the
# region between the markers; change the template instead.
OR_IMAGE_ARCHIVE_DIR="${OR_IMAGE_ARCHIVE_DIR:-/home/runner/software/openEuler-24.03-LTS-SP4}"
OR_CA_ANCHORS_DIR="${OR_CA_ANCHORS_DIR:-/home/runner/software/anchors}"
OR_CONTAINER_IMAGE="${OR_CONTAINER_IMAGE:-}"
OR_CONTAINER_NAME="${OR_CONTAINER_NAME:-}"
OR_CONTAINER_HOME="${OR_CONTAINER_HOME:-}"
declare -p OR_CONTAINER_EXTRA_ARGS >/dev/null 2>&1 || OR_CONTAINER_EXTRA_ARGS=()

or_normalize_arch() {
    case "${1,,}" in
        x86_64|amd64) printf 'x86_64\n' ;;
        aarch64|arm64) printf 'aarch64\n' ;;
        *) printf '%s\n' "${1,,}" ;;
    esac
}

or_configure_container() {
    local arch
    arch="$(or_normalize_arch "${EXPECTED_ARCH:-$(uname -m)}")"
    [ -n "${OR_CONTAINER_NAME}" ] || OR_CONTAINER_NAME="boostkit-orc-${arch}-${PERF_RUN_ID}"
    [ -n "${OR_CONTAINER_HOME}" ] || OR_CONTAINER_HOME="${PERF_WORK_DIR}/home"
    export OR_CONTAINER_NAME OR_CONTAINER_HOME
}

or_with_proxy() {
    if [ -n "${PERF_PROXY:-}" ]; then
        http_proxy="${PERF_PROXY}" https_proxy="${PERF_PROXY}" no_proxy="localhost,127.0.0.1,::1" "$@"
    else
        "$@"
    fi
}

require_or_docker() {
    if ! command -v docker >/dev/null 2>&1 || ! docker info >/dev/null 2>&1; then
        log_message 'ERROR: an accessible Docker daemon is required for the private container'
        return 30
    fi
}

verify_or_container_image_release() {
    local release
    release="$(docker run --rm --network=none "${OR_CONTAINER_IMAGE}" cat /etc/os-release 2>/dev/null)" || {
        log_message 'ERROR: cannot read the loaded openEuler image release'
        return 30
    }
    case "${release}" in
        *'24.03'*) ;;
        *) log_message 'ERROR: loaded container image is not openEuler 24.03 LTS SP4'; return 30 ;;
    esac
}

prepare_or_container_image() {
    local arch archive_name archive checksum image_url image_architecture
    arch="$(or_normalize_arch "${EXPECTED_ARCH}")"
    archive_name="openEuler-docker.${arch}.tar.xz"
    image_url="https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/${arch}/${archive_name}"
    mkdir -p "${OR_IMAGE_ARCHIVE_DIR}" "${PERF_WORK_DIR}" || return 30
    archive="${OR_IMAGE_ARCHIVE_DIR}/${archive_name}"
    checksum="${archive}.sha256sum"
    if [ ! -s "${archive}" ]; then
        log_message "downloading openEuler container image archive: ${image_url}"
        archive="${PERF_WORK_DIR}/${archive_name}"
        or_with_proxy curl -fSL --retry 3 --connect-timeout 30 -o "${archive}.part" "${image_url}" || return 30
        mv -f "${archive}.part" "${archive}" || return 30
        or_with_proxy curl -fSL --retry 3 --connect-timeout 30 -o "${checksum}" "${image_url}.sha256sum" || return 30
    fi
    if [ -s "${checksum}" ]; then
        ( cd "$(dirname "${archive}")" && sha256sum -c "$(basename "${checksum}")" ) >/dev/null || {
            log_message "ERROR: container image checksum mismatch: ${archive}"
            return 30
        }
    else
        log_message "WARNING: no checksum file next to ${archive}; relying on the pinned path only"
    fi
    log_message "loading verified openEuler container image: ${archive}"
    load_output="$(docker load --input "${archive}")" || return 30
    OR_CONTAINER_IMAGE="$(printf '%s\n' "${load_output}" | sed -nE 's/^Loaded image( ID)?: (.+)$/\2/p' | tail -n 1)"
    if [ -z "${OR_CONTAINER_IMAGE}" ] || ! docker image inspect "${OR_CONTAINER_IMAGE}" >/dev/null 2>&1; then
        log_message "ERROR: docker load did not report an inspectable image: ${load_output}"
        return 30
    fi
    image_architecture="$(docker image inspect --format '{{.Architecture}}' "${OR_CONTAINER_IMAGE}")"
    case "${arch}:${image_architecture}" in
        x86_64:amd64|aarch64:arm64) ;;
        *)
            log_message "ERROR: loaded image architecture is ${image_architecture}, expected ${arch}"
            return 30
            ;;
    esac
    verify_or_container_image_release || return $?
    export OR_CONTAINER_IMAGE
    log_message "openEuler container image is ready: ${OR_CONTAINER_IMAGE} (${image_architecture})"
}

sweep_or_stale_containers() {
    local name label names
    command -v docker >/dev/null 2>&1 || return 0
    names="$(docker ps -a --filter "name=^boostkit-orc-" --format '{{.Names}}' 2>/dev/null || true)"
    [ -n "${names}" ] || return 0
    while IFS= read -r name; do
        [ -n "${name}" ] || continue
        [ "${name}" = "${OR_CONTAINER_NAME}" ] && continue
        label="$(docker inspect --format '{{index .Config.Labels "boostkit.orc.run-id"}}' "${name}" 2>/dev/null || true)"
        [ -n "${label}" ] || continue
        [ "${label}" = "${PERF_RUN_ID}" ] && continue
        docker rm --force "${name}" >/dev/null 2>&1 || true
        log_message "removed stale container from an earlier run: ${name}"
    done <<< "${names}"
}

start_or_container() {
    local -a cert_mount=()
    local case_dir_mount_suffix=""
    or_configure_container
    require_or_docker || return $?
    if docker container inspect "${OR_CONTAINER_NAME}" >/dev/null 2>&1; then
        log_message "ERROR: refusing to reuse an existing container: ${OR_CONTAINER_NAME}"
        return 40
    fi
    sweep_or_stale_containers || true
    prepare_or_container_image || return $?
    case "${RESULTS_DIR}" in
        "${SCRIPT_DIR}"/*) ;;
        *) case_dir_mount_suffix=",readonly" ;;
    esac
    if [ -n "${PERF_PROXY:-}" ]; then
        [ -d "${OR_CA_ANCHORS_DIR}" ] || {
            log_message "ERROR: proxy CA directory is missing: ${OR_CA_ANCHORS_DIR}"
            return 30
        }
        cert_mount+=(--mount "type=bind,source=${OR_CA_ANCHORS_DIR},target=/etc/pki/ca-trust/source/anchors,readonly")
    fi
    mkdir -p "${OR_CONTAINER_HOME}" || return 40
    log_message "starting private container ${OR_CONTAINER_NAME} (host network, shared work and result directories)"
    docker run --detach --name "${OR_CONTAINER_NAME}" \
        --label "boostkit.orc.run-id=${PERF_RUN_ID}" \
        --network=host \
        --user "$(id -u):$(id -g)" \
        --ulimit nofile=1048576:1048576 \
        --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
        --mount "type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR}" \
        --mount "type=bind,source=${SCRIPT_DIR},target=${SCRIPT_DIR}${case_dir_mount_suffix}" \
        --mount type=bind,source=/etc/passwd,target=/etc/passwd,readonly \
        --mount type=bind,source=/etc/group,target=/etc/group,readonly \
        "${cert_mount[@]}" "${OR_CONTAINER_EXTRA_ARGS[@]}" \
        "${OR_CONTAINER_IMAGE}" sleep infinity >/dev/null || return 40
    if [ -n "${PERF_PROXY:-}" ]; then
        docker exec --user 0 "${OR_CONTAINER_NAME}" update-ca-trust extract || {
            log_message 'ERROR: failed to update CA trust in the container'
            return 30
        }
    fi
    if docker exec --user 0 "${OR_CONTAINER_NAME}" test -f /etc/yum.repos.d/openEuler.repo; then
        log_message 'switching private container repositories to the Huawei openEuler mirror'
        docker exec --user 0 "${OR_CONTAINER_NAME}" sed -i \
            -e '/^meta/ s/^\(.*\)$/#\1/g' \
            -e 's/repo.openeuler.org/repo.huaweicloud.com\/openeuler/g' \
            /etc/yum.repos.d/openEuler.repo || {
            log_message 'ERROR: failed to switch the container repositories to the Huawei mirror'
            return 30
        }
    fi
    log_message "private container is running: ${OR_CONTAINER_NAME}"
}

check_or_container() {
    or_configure_container
    [ "$(docker inspect --format '{{.State.Running}}' "${OR_CONTAINER_NAME}" 2>/dev/null)" = "true" ] || {
        log_message "ERROR: managed container is not running: ${OR_CONTAINER_NAME}"
        return 40
    }
}

or_docker_exec() {
    local workdir="$1" user="$2"
    shift 2
    or_configure_container
    local -a options=()
    local -a proxy=()
    [ -z "${PERF_PROXY:-}" ] || proxy=(-e "http_proxy=${PERF_PROXY}" -e "https_proxy=${PERF_PROXY}" -e 'no_proxy=localhost,127.0.0.1,::1')
    options+=("${proxy[@]}")
    options+=(-e "HOME=${OR_CONTAINER_HOME}" -e "TMPDIR=${TMPDIR:-/tmp}" -e "PERF_RUN_ID=${PERF_RUN_ID}")
    [ -z "${workdir}" ] || options+=(--workdir "${workdir}")
    [ "${user}" != "root" ] || options+=(--user 0)
    docker exec "${options[@]}" "${OR_CONTAINER_NAME}" "$@"
}

or_container_exec() { or_docker_exec '' '' "$@"; }

or_container_exec_at() {
    local workdir="$1"
    shift
    or_docker_exec "${workdir}" '' "$@"
}

or_container_exec_root() { or_docker_exec '' root "$@"; }

remove_or_container() {
    or_configure_container
    command -v docker >/dev/null 2>&1 || return 0
    docker container inspect "${OR_CONTAINER_NAME}" >/dev/null 2>&1 || return 0
    if [ "$(docker inspect --format '{{index .Config.Labels "boostkit.orc.run-id"}}' "${OR_CONTAINER_NAME}" 2>/dev/null)" != "${PERF_RUN_ID}" ]; then
        log_message "ERROR: refusing to remove a container without this task's run-id label: ${OR_CONTAINER_NAME}"
        return 60
    fi
    docker stop --time 30 "${OR_CONTAINER_NAME}" >/dev/null || return 60
    docker rm "${OR_CONTAINER_NAME}" >/dev/null || return 60
    log_message "removed managed container ${OR_CONTAINER_NAME}"
}
# >>> container-runtime:end
