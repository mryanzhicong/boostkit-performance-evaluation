#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOFTWARE_NAME="rabbitmq"
SOFTWARE_VERSION="${SOFTWARE_VERSION:-3.11.28}"
EXPECTED_ARCH="${EXPECTED_ARCH:-$(uname -m)}"
PERF_VARIANT="${PERF_VARIANT:-base}"
PERF_RUN_ID="${PERF_RUN_ID:-}"
RESULTS_DIR="${RESULTS_DIR:-}"
PERF_WORK_DIR="${PERF_WORK_DIR:-}"
PERF_ACTUAL_VERSION_FILE="${PERF_ACTUAL_VERSION_FILE:-}"

RQ_SERVER_VERSION="3.11.28"
RQ_SERVER_ARCHIVE_NAME="rabbitmq-server-generic-unix-${RQ_SERVER_VERSION}.tar.xz"
RQ_SERVER_ARCHIVE_SHA256="7b19ae061454ca1f8aeac0412673f718cb7a9b3a060b495dad0ec6345c3b8f30"
RQ_SERVER_BASE_URL="https://github.com/rabbitmq/rabbitmq-server/releases/download/v${RQ_SERVER_VERSION}"
RQ_OFFLINE_DIR="${RQ_OFFLINE_DIR:-/home/runner/software/rabbitmq}"

RQ_PERF_VERSION="2.26.0"
RQ_PERF_JAR_NAME="perf-test-${RQ_PERF_VERSION}.jar"
RQ_PERF_JAR_SHA256="51519b78d3e9fd1d2588119b4d06ca3ced1a350a80e5e70436d27a50b6200635"
RQ_PERF_BASE_URL="https://github.com/rabbitmq/rabbitmq-perf-test/releases/download/v${RQ_PERF_VERSION}"

# One perf-test invocation per scenario.  Both scenarios publish and consume a
# fixed number of 1 KiB messages; the measured wall time covers the whole
# perf-test process (connection setup, publishing, consuming, shutdown).
RQ_SCENARIOS=(fixed_1x1 fixed_4x4)

RQ_REPS="${PERF_REPS:-5}"
RQ_WARMUP_REPS="${PERF_WARMUP_REPS:-1}"
RQ_TIMEOUT_SECONDS="${RQ_TIMEOUT_SECONDS:-600}"
RQ_READY_SECONDS="${RQ_READY_SECONDS:-180}"

RQ_SERVER_HOME=""
RQ_PERF_JAR=""
RUNS_DIR=""
LOG_DIR=""
STANDALONE_OWNS_WORK_DIR="${STANDALONE_OWNS_WORK_DIR:-0}"
STANDALONE_KEEP_WORK_DIR="${STANDALONE_KEEP_WORK_DIR:-0}"
STANDALONE_STOP_DONE="${STANDALONE_STOP_DONE:-0}"
STANDALONE_CLEANUP_DONE="${STANDALONE_CLEANUP_DONE:-0}"

log_message() {
    printf '[rabbitmq] [%s] %s\n' "$(TZ=UTC-8 date '+%F %T')" "$*"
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
        PERF_WORK_DIR="/home/runner/boostkit-perf/rabbitmq/local-${PERF_RUN_ID}"
        STANDALONE_OWNS_WORK_DIR=1
    fi
    TMPDIR="${PERF_WORK_DIR}/tmp"
    if [[ -z "${PERF_ACTUAL_VERSION_FILE}" ]]; then
        PERF_ACTUAL_VERSION_FILE="${RESULTS_DIR}/actual-version.txt"
    fi
    RQ_SERVER_HOME="${PERF_WORK_DIR}/rabbitmq_server-${RQ_SERVER_VERSION}"
    RQ_PERF_JAR="${PERF_WORK_DIR}/${RQ_PERF_JAR_NAME}"
    RUNS_DIR="${RESULTS_DIR}/runs"
    LOG_DIR="${RESULTS_DIR}/logs"
    export SOFTWARE_VERSION EXPECTED_ARCH PERF_VARIANT PERF_RUN_ID RESULTS_DIR PERF_WORK_DIR
    export PERF_ACTUAL_VERSION_FILE TMPDIR RQ_REPS
}

initialize_runtime() {
    configure_runtime_paths
    mkdir -p "${RESULTS_DIR}" "${PERF_WORK_DIR}" "${RUNS_DIR}" "${LOG_DIR}" "${TMPDIR}"
}

# perf-test arguments for one fixed workload per scenario.  Both publish
# confirmed 1 KiB messages; the queue name is appended per repetition by the
# test stage, so every sample uses its own auto-delete queue.
scenario_args() {
    case "${1}" in
        fixed_1x1) printf -- '-x 1 -y 1 -s 1024 -C 20000 -f confirm\n' ;;
        fixed_4x4) printf -- '-x 4 -y 4 -s 1024 -C 5000 -f confirm\n' ;;
        *) return 1 ;;
    esac
}

verify_sha256() {
    local file="$1" expected="$2" actual
    [[ -f "${file}" ]] || {
        log_message "ERROR: file is missing: ${file}"
        return 1
    }
    actual="$(sha256sum -- "${file}" | awk '{print $1}')" || return 1
    if [[ "${actual}" != "${expected}" ]]; then
        log_message "ERROR: SHA-256 mismatch for ${file}"
        log_message "  expected: ${expected}"
        log_message "  actual:   ${actual}"
        return 1
    fi
    return 0
}

download_pinned() {
    local url_base="$1" name="$2" sha="$3" destination="$4" offline_dir="$5"
    local temporary="${destination}.part" source ok=0
    mkdir -p "$(dirname "${destination}")"
    if [[ -d "${offline_dir}" && -f "${offline_dir}/${name}" ]]; then
        cp -f -- "${offline_dir}/${name}" "${temporary}"
        if verify_sha256 "${temporary}" "${sha}"; then
            ok=1
        else
            log_message "WARNING: offline archive digest mismatch: ${offline_dir}/${name}"
        fi
    fi
    if [[ "${ok}" -ne 1 ]]; then
        rm -f -- "${temporary}"
        log_message "downloading ${url_base}/${name}"
        curl -fSL --retry 3 --retry-delay 3 --connect-timeout 30 --max-time 900 \
            -o "${temporary}" "${url_base}/${name}" || {
            log_message "ERROR: cannot download ${name}"
            return 30
        }
        verify_sha256 "${temporary}" "${sha}" || return 30
    fi
    mv -f -- "${temporary}" "${destination}"
    log_message "verified ${name} (SHA-256 ${sha})"
}

# >>> container-runtime:begin
# ==============================================================================
# Private openEuler container runtime
# ==============================================================================
# Every stage of this case runs inside a per-run openEuler 24.03 LTS SP4
# container.  The host keeps only Docker, download/verification tooling, the
# framework and the strict result parser; the broker, the load generator and
# cleanup happen inside the container.  The contract mirrors
# software/Bigdata/kafka, software/HPC/pi and software/Database/mysql.
#
# Generated by adaptation/scripts/add-container-block.py -- do not hand edit the
# region between the markers; change the template instead.
RQ_IMAGE_ARCHIVE_DIR="${RQ_IMAGE_ARCHIVE_DIR:-/home/runner/software/openEuler-24.03-LTS-SP4}"
RQ_CA_ANCHORS_DIR="${RQ_CA_ANCHORS_DIR:-/home/runner/software/anchors}"
RQ_CONTAINER_IMAGE="${RQ_CONTAINER_IMAGE:-}"
RQ_CONTAINER_NAME="${RQ_CONTAINER_NAME:-}"
RQ_CONTAINER_HOME="${RQ_CONTAINER_HOME:-}"
declare -p RQ_CONTAINER_EXTRA_ARGS >/dev/null 2>&1 || RQ_CONTAINER_EXTRA_ARGS=()

rq_normalize_arch() {
    case "${1,,}" in
        x86_64|amd64) printf 'x86_64\n' ;;
        aarch64|arm64) printf 'aarch64\n' ;;
        *) printf '%s\n' "${1,,}" ;;
    esac
}

rq_configure_container() {
    local arch
    arch="$(rq_normalize_arch "${EXPECTED_ARCH:-$(uname -m)}")"
    [ -n "${RQ_CONTAINER_NAME}" ] || RQ_CONTAINER_NAME="boostkit-rabbitmq-${arch}-${PERF_RUN_ID}"
    [ -n "${RQ_CONTAINER_HOME}" ] || RQ_CONTAINER_HOME="${PERF_WORK_DIR}/home"
    export RQ_CONTAINER_NAME RQ_CONTAINER_HOME
}

rq_with_proxy() {
    if [ -n "${PERF_PROXY:-}" ]; then
        http_proxy="${PERF_PROXY}" https_proxy="${PERF_PROXY}" no_proxy="localhost,127.0.0.1,::1" "$@"
    else
        "$@"
    fi
}

require_rq_docker() {
    if ! command -v docker >/dev/null 2>&1 || ! docker info >/dev/null 2>&1; then
        log_message 'ERROR: an accessible Docker daemon is required for the private container'
        return 30
    fi
}

verify_rq_container_image_release() {
    local release
    release="$(docker run --rm --network=none "${RQ_CONTAINER_IMAGE}" cat /etc/os-release 2>/dev/null)" || {
        log_message 'ERROR: cannot read the loaded openEuler image release'
        return 30
    }
    case "${release}" in
        *'24.03'*) ;;
        *) log_message 'ERROR: loaded container image is not openEuler 24.03 LTS SP4'; return 30 ;;
    esac
}

prepare_rq_container_image() {
    local arch archive_name archive checksum image_url image_architecture
    arch="$(rq_normalize_arch "${EXPECTED_ARCH}")"
    archive_name="openEuler-docker.${arch}.tar.xz"
    image_url="https://repo.openeuler.org/openEuler-24.03-LTS-SP4/docker_img/${arch}/${archive_name}"
    mkdir -p "${RQ_IMAGE_ARCHIVE_DIR}" "${PERF_WORK_DIR}" || return 30
    archive="${RQ_IMAGE_ARCHIVE_DIR}/${archive_name}"
    checksum="${archive}.sha256sum"
    if [ ! -s "${archive}" ]; then
        log_message "downloading openEuler container image archive: ${image_url}"
        archive="${PERF_WORK_DIR}/${archive_name}"
        rq_with_proxy curl -fSL --retry 3 --connect-timeout 30 -o "${archive}.part" "${image_url}" || return 30
        mv -f "${archive}.part" "${archive}" || return 30
        rq_with_proxy curl -fSL --retry 3 --connect-timeout 30 -o "${checksum}" "${image_url}.sha256sum" || return 30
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
    RQ_CONTAINER_IMAGE="$(printf '%s\n' "${load_output}" | sed -nE 's/^Loaded image( ID)?: (.+)$/\2/p' | tail -n 1)"
    if [ -z "${RQ_CONTAINER_IMAGE}" ] || ! docker image inspect "${RQ_CONTAINER_IMAGE}" >/dev/null 2>&1; then
        log_message "ERROR: docker load did not report an inspectable image: ${load_output}"
        return 30
    fi
    image_architecture="$(docker image inspect --format '{{.Architecture}}' "${RQ_CONTAINER_IMAGE}")"
    case "${arch}:${image_architecture}" in
        x86_64:amd64|aarch64:arm64) ;;
        *)
            log_message "ERROR: loaded image architecture is ${image_architecture}, expected ${arch}"
            return 30
            ;;
    esac
    verify_rq_container_image_release || return $?
    export RQ_CONTAINER_IMAGE
    log_message "openEuler container image is ready: ${RQ_CONTAINER_IMAGE} (${image_architecture})"
}

sweep_rq_stale_containers() {
    local name label names
    command -v docker >/dev/null 2>&1 || return 0
    names="$(docker ps -a --filter "name=^boostkit-rabbitmq-" --format '{{.Names}}' 2>/dev/null || true)"
    [ -n "${names}" ] || return 0
    while IFS= read -r name; do
        [ -n "${name}" ] || continue
        [ "${name}" = "${RQ_CONTAINER_NAME}" ] && continue
        label="$(docker inspect --format '{{index .Config.Labels "boostkit.rabbitmq.run-id"}}' "${name}" 2>/dev/null || true)"
        [ -n "${label}" ] || continue
        [ "${label}" = "${PERF_RUN_ID}" ] && continue
        docker rm --force "${name}" >/dev/null 2>&1 || true
        log_message "removed stale container from an earlier run: ${name}"
    done <<< "${names}"
}

start_rq_container() {
    local -a cert_mount=()
    local case_dir_mount_suffix=""
    rq_configure_container
    require_rq_docker || return $?
    if docker container inspect "${RQ_CONTAINER_NAME}" >/dev/null 2>&1; then
        log_message "ERROR: refusing to reuse an existing container: ${RQ_CONTAINER_NAME}"
        return 40
    fi
    sweep_rq_stale_containers || true
    prepare_rq_container_image || return $?
    case "${RESULTS_DIR}" in
        "${SCRIPT_DIR}"/*) ;;
        *) case_dir_mount_suffix=",readonly" ;;
    esac
    if [ -n "${PERF_PROXY:-}" ]; then
        [ -d "${RQ_CA_ANCHORS_DIR}" ] || {
            log_message "ERROR: proxy CA directory is missing: ${RQ_CA_ANCHORS_DIR}"
            return 30
        }
        cert_mount+=(--mount "type=bind,source=${RQ_CA_ANCHORS_DIR},target=/etc/pki/ca-trust/source/anchors,readonly")
    fi
    mkdir -p "${RQ_CONTAINER_HOME}" || return 40
    log_message "starting private container ${RQ_CONTAINER_NAME} (host network, shared work and result directories)"
    docker run --detach --name "${RQ_CONTAINER_NAME}" \
        --label "boostkit.rabbitmq.run-id=${PERF_RUN_ID}" \
        --network=host \
        --user "$(id -u):$(id -g)" \
        --ulimit nofile=1048576:1048576 \
        --mount "type=bind,source=${PERF_WORK_DIR},target=${PERF_WORK_DIR}" \
        --mount "type=bind,source=${RESULTS_DIR},target=${RESULTS_DIR}" \
        --mount "type=bind,source=${SCRIPT_DIR},target=${SCRIPT_DIR}${case_dir_mount_suffix}" \
        --mount type=bind,source=/etc/passwd,target=/etc/passwd,readonly \
        --mount type=bind,source=/etc/group,target=/etc/group,readonly \
        "${cert_mount[@]}" "${RQ_CONTAINER_EXTRA_ARGS[@]}" \
        "${RQ_CONTAINER_IMAGE}" sleep infinity >/dev/null || return 40
    if [ -n "${PERF_PROXY:-}" ]; then
        docker exec --user 0 "${RQ_CONTAINER_NAME}" update-ca-trust extract || {
            log_message 'ERROR: failed to update CA trust in the container'
            return 30
        }
    fi
    if docker exec --user 0 "${RQ_CONTAINER_NAME}" test -f /etc/yum.repos.d/openEuler.repo; then
        log_message 'switching private container repositories to the Huawei openEuler mirror'
        docker exec --user 0 "${RQ_CONTAINER_NAME}" sed -i \
            -e '/^meta/ s/^\(.*\)$/#\1/g' \
            -e 's/repo.openeuler.org/repo.huaweicloud.com\/openeuler/g' \
            /etc/yum.repos.d/openEuler.repo || {
            log_message 'ERROR: failed to switch the container repositories to the Huawei mirror'
            return 30
        }
    fi
    log_message "private container is running: ${RQ_CONTAINER_NAME}"
}

check_rq_container() {
    rq_configure_container
    [ "$(docker inspect --format '{{.State.Running}}' "${RQ_CONTAINER_NAME}" 2>/dev/null)" = "true" ] || {
        log_message "ERROR: managed container is not running: ${RQ_CONTAINER_NAME}"
        return 40
    }
}

rq_docker_exec() {
    local workdir="$1" user="$2"
    shift 2
    rq_configure_container
    local -a options=()
    local -a proxy=()
    [ -z "${PERF_PROXY:-}" ] || proxy=(-e "http_proxy=${PERF_PROXY}" -e "https_proxy=${PERF_PROXY}" -e 'no_proxy=localhost,127.0.0.1,::1')
    options+=("${proxy[@]}")
    options+=(-e "HOME=${RQ_CONTAINER_HOME}" -e "TMPDIR=${TMPDIR:-/tmp}" -e "PERF_RUN_ID=${PERF_RUN_ID}")
    [ -z "${workdir}" ] || options+=(--workdir "${workdir}")
    [ "${user}" != "root" ] || options+=(--user 0)
    docker exec "${options[@]}" "${RQ_CONTAINER_NAME}" "$@"
}

rq_container_exec() { rq_docker_exec '' '' "$@"; }

rq_container_exec_at() {
    local workdir="$1"
    shift
    rq_docker_exec "${workdir}" '' "$@"
}

rq_container_exec_root() { rq_docker_exec '' root "$@"; }

remove_rq_container() {
    rq_configure_container
    command -v docker >/dev/null 2>&1 || return 0
    docker container inspect "${RQ_CONTAINER_NAME}" >/dev/null 2>&1 || return 0
    if [ "$(docker inspect --format '{{index .Config.Labels "boostkit.rabbitmq.run-id"}}' "${RQ_CONTAINER_NAME}" 2>/dev/null)" != "${PERF_RUN_ID}" ]; then
        log_message "ERROR: refusing to remove a container without this task's run-id label: ${RQ_CONTAINER_NAME}"
        return 60
    fi
    docker stop --time 30 "${RQ_CONTAINER_NAME}" >/dev/null || return 60
    docker rm "${RQ_CONTAINER_NAME}" >/dev/null || return 60
    log_message "removed managed container ${RQ_CONTAINER_NAME}"
}
# >>> container-runtime:end
