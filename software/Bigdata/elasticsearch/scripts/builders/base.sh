#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

ES_BUILD_DEPENDENCIES=(
    tar gzip bzip2 unzip curl git jq coreutils findutils which procps-ng
    gcc gcc-c++ make python3 python3-devel python3-pip
    libffi-devel openssl-devel zlib-devel ca-certificates
)

install_build_dependencies() {
    local -a dnf_options=()
    if [[ -n "${PERF_PROXY}" ]]; then
        dnf_options+=("--setopt=proxy=${PERF_PROXY}")
    fi
    log_message "installing Elasticsearch and ESRally dependencies inside the private container"
    container_exec_root dnf "${dnf_options[@]}" install -y "${ES_BUILD_DEPENDENCIES[@]}" || {
        log_message "ERROR: failed to install dependencies in the Elasticsearch container"
        return 30
    }
    if [[ "$(id -u)" -eq 0 ]]; then
        container_exec_root bash -c 'id -u elastic >/dev/null 2>&1 || useradd -m -U elastic' || {
            log_message "ERROR: failed to create non-root elastic user inside container"
            return 30
        }
    fi
}

fetch_elasticsearch_archive() {
    container_exec env \
        "ARCHIVE=${ES_ARCHIVE}" \
        "ARCHIVE_NAME=$(basename "${ES_ARCHIVE}")" \
        "OFFLINE=${ES_OFFLINE_DIR}" \
        "URL=${ES_DOWNLOAD_URL}" \
        "SHA512=${ES_SHA512}" \
        bash -c '
            set -euo pipefail
            mkdir -p "$(dirname "${ARCHIVE}")"
            if [[ -s "${OFFLINE}/${ARCHIVE_NAME}" ]]; then
                echo "[build] using offline Elasticsearch archive ${OFFLINE}/${ARCHIVE_NAME}"
                cp "${OFFLINE}/${ARCHIVE_NAME}" "${ARCHIVE}"
            else
                echo "[build] downloading Elasticsearch archive ${URL}"
                curl -fsSL --retry 5 --retry-all-errors --connect-timeout 30 -o "${ARCHIVE}" "${URL}"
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
    ' || {
        log_message "ERROR: failed to extract the Elasticsearch archive"
        return 30
    }
}

install_esrally() {
    local wheel_archive="${ES_OFFLINE_DIR}/esrally-${ESRALLY_VERSION}-wheelhouse-${EXPECTED_ARCH}.tar.gz"
    local wheel_dir="${ES_OFFLINE_DIR}/wheelhouse-${EXPECTED_ARCH}"
    container_exec env \
        "VENV=${ES_RALLY_VENV}" \
        "ESRALLY_VER=${ESRALLY_VERSION}" \
        "WHEEL_ARCHIVE=${wheel_archive}" \
        "WHEEL_DIR=${wheel_dir}" \
        "WORK=${PERF_WORK_DIR}" \
        "PYPI_URL=${ES_PYPI_INDEX_URL}" \
        "RESULTS=${RESULTS_DIR}" \
        bash -c '
            set -euo pipefail
            python3 -m venv "${VENV}"
            if [[ -s "${WHEEL_ARCHIVE}" ]]; then
                echo "[build] installing esrally==${ESRALLY_VER} from offline wheelhouse archive ${WHEEL_ARCHIVE}"
                rm -rf "${WORK}/wheelhouse"
                mkdir -p "${WORK}/wheelhouse"
                tar -xzf "${WHEEL_ARCHIVE}" -C "${WORK}/wheelhouse"
                wheel_root="${WORK}/wheelhouse"
                if [[ -d "${WORK}/wheelhouse/wheelhouse" ]]; then
                    wheel_root="${WORK}/wheelhouse/wheelhouse"
                fi
                "${VENV}/bin/pip" install --no-index --find-links "${wheel_root}" "esrally==${ESRALLY_VER}"
            elif [[ -d "${WHEEL_DIR}" ]]; then
                echo "[build] installing esrally==${ESRALLY_VER} from offline wheelhouse directory ${WHEEL_DIR}"
                "${VENV}/bin/pip" install --no-index --find-links "${WHEEL_DIR}" "esrally==${ESRALLY_VER}"
            else
                echo "[build] downloading esrally==${ESRALLY_VER} via pip"
                mkdir -p "${WORK}/pip-cache"
                pip_args=(--cache-dir "${WORK}/pip-cache")
                if [[ -n "${PYPI_URL}" ]]; then
                    pip_args+=(-i "${PYPI_URL}")
                fi
                "${VENV}/bin/pip" install "${pip_args[@]}" --upgrade pip
                "${VENV}/bin/pip" install "${pip_args[@]}" "esrally==${ESRALLY_VER}"
            fi
            "${VENV}/bin/esrally" --version | tee "${RESULTS}/esrally_version.txt"
            "${VENV}/bin/pip" freeze > "${RESULTS}/python_dependencies.txt"
        ' || {
        log_message "ERROR: failed to install or verify ESRally ${ESRALLY_VERSION}"
        return 30
    }
    local reported
    reported="$(tr -d '\r' < "${RESULTS_DIR}/esrally_version.txt" | head -n 1)"
    if [[ "${reported}" != *"${ESRALLY_VERSION}"* ]]; then
        log_message "ERROR: installed ESRally version mismatch (expected ${ESRALLY_VERSION}, got ${reported})"
        return 30
    fi
}

write_rally_ini() {
    mkdir -p "${ES_RALLY_HOME}/benchmarks/tracks" \
             "${ES_RALLY_HOME}/benchmarks/teams" \
             "${ES_RALLY_HOME}/benchmarks/data" \
             "${ES_RALLY_HOME}/benchmarks/races" \
             "${ES_RALLY_HOME}/logs" || return 30

    cat > "${ES_RALLY_HOME}/rally.ini" <<INI
[meta]
config.version = 17

[system]
env.name = boostkit

[node]
root.dir = ${ES_RALLY_HOME}/benchmarks
src.root.dir = ${ES_RALLY_HOME}/benchmarks/src

[source]
remote.repo.url = https://github.com/elastic/elasticsearch.git
elasticsearch.src.subdir = elasticsearch

[benchmarks]
local.dataset.cache = ${ES_RALLY_HOME}/benchmarks/data

[reporting]
datastore.type = in-memory
datastore.host =
datastore.port =
datastore.secure =
datastore.user =
datastore.password =

[tracks]
default.url = ${ES_RALLY_TRACKS_URL}

[teams]
default.url = ${ES_RALLY_TEAMS_URL}

[defaults]
preserve_benchmark_candidate = false

[distributions]
release.cache = true
INI
}

stage_rally_cache() {
    write_rally_ini || return $?
    local tracks_clone_url teams_clone_url
    tracks_clone_url="$(github_download_url "${ES_RALLY_TRACKS_URL}")"
    teams_clone_url="$(github_download_url "${ES_RALLY_TEAMS_URL}")"

    container_exec env \
        "RALLY_HOME=${ES_RALLY_HOME}" \
        "OFFLINE=${ES_OFFLINE_DIR}" \
        "TRACK_BRANCH=${ES_RALLY_TRACK_BRANCH}" \
        "TRACKS_URL=${tracks_clone_url}" \
        "TEAMS_URL=${teams_clone_url}" \
        "CORPUS_URL=${ES_GEONAMES_CORPUS_URL}" \
        "CORPUS_1K_URL=${ES_GEONAMES_CORPUS_1K_URL}" \
        "CORPUS_BYTES=${ES_GEONAMES_CORPUS_BYTES}" \
        "CORPUS_1K_BYTES=${ES_GEONAMES_CORPUS_1K_BYTES}" \
        "TEST_MODE=${ES_RALLY_TEST_MODE}" \
        bash -c '
            set -euo pipefail
            bench="${RALLY_HOME}/benchmarks"
            mkdir -p "${bench}/tracks" "${bench}/teams" "${bench}/data/geonames" "${bench}/races"

            # 1. Combined offline Rally cache archive or directory (preferred).
            if [[ -s "${OFFLINE}/rally-geonames-cache.tar.gz" ]]; then
                echo "[build] staging combined offline Rally cache ${OFFLINE}/rally-geonames-cache.tar.gz"
                tar -xzf "${OFFLINE}/rally-geonames-cache.tar.gz" -C "${bench}"
            elif [[ -d "${OFFLINE}/rally-cache/tracks" && -d "${OFFLINE}/rally-cache/teams" ]]; then
                echo "[build] staging combined offline Rally cache directory ${OFFLINE}/rally-cache"
                cp -a "${OFFLINE}/rally-cache/tracks/." "${bench}/tracks/"
                cp -a "${OFFLINE}/rally-cache/teams/." "${bench}/teams/"
                if [[ -d "${OFFLINE}/rally-cache/data" ]]; then
                    cp -a "${OFFLINE}/rally-cache/data/." "${bench}/data/"
                fi
            fi

            # 2. Tracks repository (offline archive first, git clone fallback).
            if [[ ! -f "${bench}/tracks/default/geonames/track.json" ]]; then
                rm -rf "${bench}/tracks/default"
                if [[ -s "${OFFLINE}/rally-tracks-${TRACK_BRANCH}.tar.gz" ]]; then
                    echo "[build] staging offline rally-tracks from ${OFFLINE}/rally-tracks-${TRACK_BRANCH}.tar.gz"
                    mkdir -p "${bench}/tracks/default"
                    tar -xzf "${OFFLINE}/rally-tracks-${TRACK_BRANCH}.tar.gz" -C "${bench}/tracks/default"
                elif [[ -s "${OFFLINE}/rally-tracks.tar.gz" ]]; then
                    echo "[build] staging offline rally-tracks from ${OFFLINE}/rally-tracks.tar.gz"
                    mkdir -p "${bench}/tracks/default"
                    tar -xzf "${OFFLINE}/rally-tracks.tar.gz" -C "${bench}/tracks/default"
                else
                    echo "[build] cloning rally-tracks (branch ${TRACK_BRANCH}) from ${TRACKS_URL}"
                    git clone --depth 1 --branch "${TRACK_BRANCH}" "${TRACKS_URL}" "${bench}/tracks/default"
                fi
            fi
            # Unwrap single top-level directory if archive contained a wrapper folder.
            if [[ ! -f "${bench}/tracks/default/geonames/track.json" ]]; then
                nested="$(find "${bench}/tracks/default" -maxdepth 2 -path "*/geonames/track.json" | head -n 1 || true)"
                if [[ -n "${nested}" ]]; then
                    nested_root="$(dirname "$(dirname "${nested}")")"
                    mv "${nested_root}" "${bench}/tracks/default.tmp"
                    rm -rf "${bench}/tracks/default"
                    mv "${bench}/tracks/default.tmp" "${bench}/tracks/default"
                fi
            fi
            test -f "${bench}/tracks/default/geonames/track.json"

            # 3. Teams repository (offline archive first, git clone fallback).
            if [[ ! -d "${bench}/teams/default/cars" ]]; then
                rm -rf "${bench}/teams/default"
                if [[ -s "${OFFLINE}/rally-teams-${TRACK_BRANCH}.tar.gz" ]]; then
                    echo "[build] staging offline rally-teams from ${OFFLINE}/rally-teams-${TRACK_BRANCH}.tar.gz"
                    mkdir -p "${bench}/teams/default"
                    tar -xzf "${OFFLINE}/rally-teams-${TRACK_BRANCH}.tar.gz" -C "${bench}/teams/default"
                elif [[ -s "${OFFLINE}/rally-teams.tar.gz" ]]; then
                    echo "[build] staging offline rally-teams from ${OFFLINE}/rally-teams.tar.gz"
                    mkdir -p "${bench}/teams/default"
                    tar -xzf "${OFFLINE}/rally-teams.tar.gz" -C "${bench}/teams/default"
                else
                    echo "[build] cloning rally-teams (branch ${TRACK_BRANCH}) from ${TEAMS_URL}"
                    git clone --depth 1 --branch "${TRACK_BRANCH}" "${TEAMS_URL}" "${bench}/teams/default"
                fi
            fi
            if [[ ! -d "${bench}/teams/default/cars" ]]; then
                nested="$(find "${bench}/teams/default" -maxdepth 2 -type d -name cars | head -n 1 || true)"
                if [[ -n "${nested}" ]]; then
                    nested_root="$(dirname "${nested}")"
                    mv "${nested_root}" "${bench}/teams/default.tmp"
                    rm -rf "${bench}/teams/default"
                    mv "${bench}/teams/default.tmp" "${bench}/teams/default"
                fi
            fi
            test -d "${bench}/teams/default/cars"

            # Ensure tracks/teams are valid git repos on the expected branch for ESRally offline checks.
            for repo_dir in "${bench}/tracks/default" "${bench}/teams/default"; do
                if [[ ! -d "${repo_dir}/.git" ]]; then
                    git -C "${repo_dir}" init -q -b "${TRACK_BRANCH}"
                    git -C "${repo_dir}" config user.email "rally@local"
                    git -C "${repo_dir}" config user.name "rally"
                    git -C "${repo_dir}" add -A
                    git -C "${repo_dir}" commit -q -m "offline snapshot"
                fi
            done

            # 4. Geonames corpus (offline first, download fallback, exact byte-size verification).
            stage_corpus() {
                local filename="$1" expected_bytes="$2" url="$3"
                local dst="${bench}/data/geonames/${filename}"
                if [[ ! -f "${dst}" || "$(stat -c %s "${dst}")" != "${expected_bytes}" ]]; then
                    if [[ -f "${OFFLINE}/${filename}" ]]; then
                        echo "[build] staging offline corpus ${OFFLINE}/${filename}"
                        cp "${OFFLINE}/${filename}" "${dst}"
                    elif [[ -f "${OFFLINE}/geonames/${filename}" ]]; then
                        echo "[build] staging offline corpus ${OFFLINE}/geonames/${filename}"
                        cp "${OFFLINE}/geonames/${filename}" "${dst}"
                    else
                        echo "[build] downloading geonames corpus ${url}"
                        curl -fsSL --retry 5 --retry-all-errors --connect-timeout 30 -o "${dst}" "${url}"
                    fi
                fi
                local actual_bytes
                actual_bytes="$(stat -c %s "${dst}")"
                if [[ "${actual_bytes}" != "${expected_bytes}" ]]; then
                    echo "ERROR: corpus ${dst} size is ${actual_bytes}, expected ${expected_bytes}" >&2
                    exit 1
                fi
            }

            if [[ "${TEST_MODE}" == "1" ]]; then
                stage_corpus "documents-2-1k.json.bz2" "${CORPUS_1K_BYTES}" "${CORPUS_1K_URL}"
            else
                stage_corpus "documents-2.json.bz2" "${CORPUS_BYTES}" "${CORPUS_URL}"
            fi
        ' || {
        log_message "ERROR: failed to stage ESRally tracks/teams/corpus cache"
        return 30
    }

    # Inspect only the workload this case will run, and record Rally's full output.
    local track_check_log="${RESULTS_DIR}/rally_track_check.log"
    container_exec "${ES_RALLY_VENV}/bin/esrally" list tracks \
        "--track-path=${ES_RALLY_TRACK_PATH}" --offline 2>&1 | tee "${track_check_log}" || {
        log_message "ERROR: failed to load ESRally track ${ES_RALLY_TRACK_PATH}; see ${track_check_log}"
        return 30
    }
    local rendered_track="${RESULTS_DIR}/rally_track_rendered.json" track_params
    track_params="$(es_rally_track_params)"
    if ! container_exec "${ES_RALLY_VENV}/bin/esrally" render-track \
        "--track-path=${ES_RALLY_TRACK_PATH}" "--track-params=${track_params}" \
        --build-flavor=default --offline "--output-path=${rendered_track}" 2>&1 | tee -a "${track_check_log}"; then
        log_message "ERROR: failed to render ESRally track; see ${track_check_log}"
        return 30
    fi
    python3 "${SCRIPT_DIR}/scripts/results/check_track.py" "${rendered_track}" "${ES_RALLY_CHALLENGE}" \
        "${ES_GEONAMES_DOCUMENT_COUNT}" "${ES_GEONAMES_CORPUS_BYTES}" "${ES_GEONAMES_CORPUS_UNCOMPRESSED_BYTES}" \
        2>&1 | tee -a "${track_check_log}" || return 30
    log_message "staged and verified ESRally offline track cache (${ES_RALLY_TRACK}, branch ${ES_RALLY_TRACK_BRANCH})"
}

verify_elasticsearch_build() {
    local version_output
    version_output="$(container_exec env "ES_JAVA_HOME=${ES_HOME}/jdk" "${ES_HOME}/bin/elasticsearch" --version 2>&1 || true)"
    if [[ "${version_output}" != *"${SOFTWARE_VERSION}"* ]]; then
        log_message "ERROR: built Elasticsearch does not report ${SOFTWARE_VERSION}: ${version_output:-no output}"
        return 40
    fi
    printf '%s\n' "${SOFTWARE_VERSION}" > "${PERF_ACTUAL_VERSION_FILE}" || return 40
    log_message "verified Elasticsearch build: ${version_output}"
}

build_elasticsearch_base() {
    initialize_runtime || return $?
    if [[ -e "${ES_HOME}" || -e "${ES_RUNTIME_DIR}" ]]; then
        log_message "ERROR: Elasticsearch build paths are not clean under ${PERF_WORK_DIR}"
        return 20
    fi
    require_elasticsearch_container || return $?
    install_build_dependencies || return $?
    fetch_elasticsearch_archive || return $?
    extract_elasticsearch || return $?
    install_esrally || return $?
    stage_rally_cache || return $?
    verify_elasticsearch_build || return $?
    log_message "Elasticsearch ${SOFTWARE_VERSION} + ESRally ${ESRALLY_VERSION} base build finished in ${ES_CONTAINER_NAME}"
}
