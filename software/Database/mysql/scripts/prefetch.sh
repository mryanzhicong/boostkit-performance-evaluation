#!/usr/bin/env bash
# ==============================================================================
# mysql 8.0.43 optimized -- prefetch every offline dependency on the runner.
# ==============================================================================
# The Blue pipeline runs this script before the measured build/start/test
# stages so the runner never has to download large archives or clone
# repositories while the benchmark is running.  Everything is written to the
# shared, read-only-for-the-build input directory MYSQL_OFFLINE_DIR; the
# builder scripts read that directory first and only fall back to the network
# when a file is missing.
#
# It is idempotent: an already-valid archive/bundle is left untouched, and a
# truncated or stale one is replaced.  It only runs on the A-FOT architecture
# (aarch64); other architectures exit successfully without doing anything.
source "$(dirname "${BASH_SOURCE[0]}")/builders/optimized.sh"

# Keep these in sync with prepare_sysbench.sh: the prefetched bundles must
# contain exactly the pinned commits the build expects.
sysbench_repository="https://github.com/akopytov/sysbench.git"
sysbench_ref="1.0.20"
sysbench_commit="ebf1c90"
luajit_repository="https://github.com/LuaJIT/LuaJIT.git"
luajit_commit="c6ffc141a8762b41703f9287d63d93622a13dd8f"

prefetch_archive() {
    local name="$1"
    shift
    local destination="${MYSQL_OFFLINE_DIR}/${name}"

    if [[ -s "${destination}" ]]; then
        if tar -tzf "${destination}" >/dev/null 2>&1; then
            log_message "prefetched archive is ready: ${destination}"
            return 0
        fi
        log_message "WARNING: ${destination} is not a readable gzip archive; removing it"
        rm -f -- "${destination}"
    fi
    mysql_afot_download "${destination}" "$@" || return $?
    if ! tar -tzf "${destination}" >/dev/null 2>&1; then
        rm -f -- "${destination}"
        log_message "ERROR: downloaded ${destination} is not a readable gzip archive"
        return 30
    fi
    log_message "prefetched archive: ${destination}"
}

prefetch_afot() {
    local checkout="${MYSQL_OFFLINE_DIR}/A-FOT"
    local bundle="${MYSQL_OFFLINE_DIR}/A-FOT.bundle"

    if [[ -d "${checkout}/.git" && -x "${checkout}/a-fot" && -s "${checkout}/auto_cfgo.sh" ]]; then
        log_message "prefetched A-FOT checkout is ready: ${checkout}"
    else
        rm -rf -- "${checkout}"
        if [[ -s "${bundle}" ]] && git clone --quiet "${bundle}" "${checkout}"; then
            log_message "restored A-FOT checkout from ${bundle}"
        else
            log_message "cloning A-FOT ${MYSQL_OPTIMIZED_AFOT_REPO} (${MYSQL_OPTIMIZED_AFOT_BRANCH})"
            git clone --quiet --branch "${MYSQL_OPTIMIZED_AFOT_BRANCH}" \
                "${MYSQL_OPTIMIZED_AFOT_REPO}" "${checkout}" || return 30
        fi
    fi
    if [[ ! -x "${checkout}/a-fot" || ! -s "${checkout}/auto_cfgo.sh" ]]; then
        log_message "ERROR: ${checkout} does not contain a-fot and auto_cfgo.sh"
        return 30
    fi
    if [[ ! -s "${bundle}" ]] || \
       ! git -C "${checkout}" bundle verify "${bundle}" >/dev/null 2>&1; then
        git -C "${checkout}" bundle create "${bundle}.part" --all || return 30
        mv -f -- "${bundle}.part" "${bundle}" || return 30
    fi
    log_message "prefetched A-FOT bundle: ${bundle} (commit $(git -C "${checkout}" rev-parse HEAD))"
}

prefetch_sysbench() {
    local bundle="${MYSQL_OFFLINE_DIR}/sysbench-1.0.20.bundle"
    local temporary

    if [[ -s "${bundle}" ]]; then
        temporary="$(mktemp -d)"
        if git clone --quiet --branch "${sysbench_ref}" \
               "${bundle}" "${temporary}/sysbench" 2>/dev/null && \
           [[ "$(git -C "${temporary}/sysbench" rev-parse --short=7 HEAD)" == "${sysbench_commit}" ]]; then
            rm -rf -- "${temporary}"
            log_message "prefetched Sysbench bundle is ready: ${bundle}"
            return 0
        fi
        rm -rf -- "${temporary}"
        log_message "WARNING: ${bundle} is stale or unreadable; recreating it"
        rm -f -- "${bundle}"
    fi
    temporary="$(mktemp -d)"
    if ! git clone --quiet --branch "${sysbench_ref}" \
        "${sysbench_repository}" "${temporary}/sysbench"; then
        rm -rf -- "${temporary}"
        log_message "ERROR: cannot clone Sysbench ${sysbench_ref}"
        return 30
    fi
    if [[ "$(git -C "${temporary}/sysbench" rev-parse --short=7 HEAD)" != "${sysbench_commit}" ]]; then
        rm -rf -- "${temporary}"
        log_message "ERROR: Sysbench ${sysbench_ref} resolved to an unexpected commit"
        return 30
    fi
    git -C "${temporary}/sysbench" bundle create "${bundle}.part" --all || {
        rm -rf -- "${temporary}"
        rm -f -- "${bundle}.part"
        return 30
    }
    mv -f -- "${bundle}.part" "${bundle}" || {
        rm -rf -- "${temporary}"
        return 30
    }
    rm -rf -- "${temporary}"
    temporary="$(mktemp -d)"
    if ! git clone --quiet --branch "${sysbench_ref}" \
           "${bundle}" "${temporary}/sysbench" 2>/dev/null || \
       [[ "$(git -C "${temporary}/sysbench" rev-parse --short=7 HEAD)" != "${sysbench_commit}" ]]; then
        rm -rf -- "${temporary}"
        rm -f -- "${bundle}"
        log_message "ERROR: created Sysbench bundle cannot be cloned"
        return 30
    fi
    rm -rf -- "${temporary}"
    log_message "prefetched Sysbench bundle: ${bundle}"
}

prefetch_luajit() {
    local bundle="${MYSQL_OFFLINE_DIR}/luajit-v2.1.bundle"
    local temporary

    if [[ -s "${bundle}" ]]; then
        temporary="$(mktemp -d)"
        git init -q "${temporary}"
        if git -C "${temporary}" fetch --quiet "${bundle}" "${luajit_commit}" 2>/dev/null; then
            rm -rf -- "${temporary}"
            log_message "prefetched LuaJIT bundle is ready: ${bundle}"
            return 0
        fi
        rm -rf -- "${temporary}"
        log_message "WARNING: ${bundle} does not contain ${luajit_commit}; recreating it"
        rm -f -- "${bundle}"
    fi
    temporary="$(mktemp -d)"
    if ! git clone --quiet "${luajit_repository}" "${temporary}/luajit"; then
        rm -rf -- "${temporary}"
        log_message "ERROR: cannot clone LuaJIT"
        return 30
    fi
    if ! git -C "${temporary}/luajit" cat-file -e "${luajit_commit}^{commit}" 2>/dev/null; then
        if ! git -C "${temporary}/luajit" fetch --quiet origin "${luajit_commit}"; then
            rm -rf -- "${temporary}"
            log_message "ERROR: LuaJIT commit ${luajit_commit} is unavailable"
            return 30
        fi
    fi
    git -C "${temporary}/luajit" checkout --quiet --detach "${luajit_commit}" || {
        rm -rf -- "${temporary}"
        return 30
    }
    git -C "${temporary}/luajit" branch -f prefetched "${luajit_commit}" || {
        rm -rf -- "${temporary}"
        return 30
    }
    git -C "${temporary}/luajit" bundle create "${bundle}.part" \
        refs/heads/prefetched || {
        rm -rf -- "${temporary}"
        rm -f -- "${bundle}.part"
        return 30
    }
    mv -f -- "${bundle}.part" "${bundle}" || {
        rm -rf -- "${temporary}"
        return 30
    }
    rm -rf -- "${temporary}"
    log_message "prefetched LuaJIT bundle: ${bundle}"
}

prefetch_container_rpms() {
    local rpm_dir="${MYSQL_OFFLINE_RPM_DIR}"
    local image_archive="${MYSQL_IMAGE_ARCHIVE_DIR}/openEuler-docker.${EXPECTED_ARCH}.tar.xz"
    local image_name=""
    local load_output
    local proxy_option=""
    local dnf_command
    local rpms_ready=0

    if ! mkdir -p "${rpm_dir}"; then
        log_message "ERROR: cannot create the container RPM directory ${rpm_dir}"
        return 30
    fi
    if compgen -G "${rpm_dir}/libaio-*oe2403sp4*.rpm" >/dev/null && \
       compgen -G "${rpm_dir}/numactl-libs-*oe2403sp4*.rpm" >/dev/null; then
        log_message "prefetched container RPMs are ready: ${rpm_dir}"
        rpms_ready=1
    fi
    if [[ "${rpms_ready}" -eq 0 ]] && compgen -G "${rpm_dir}/*.rpm" >/dev/null; then
        log_message "removing container RPMs that do not match openEuler 24.03 LTS SP4"
        rm -f -- "${rpm_dir}"/*.rpm
    fi
    if ! command -v docker >/dev/null 2>&1 || ! docker info >/dev/null 2>&1; then
        log_message "WARNING: Docker is unavailable; skipping container RPM prefetch"
        return 0
    fi
    image_name="$(docker images --format '{{.Repository}}:{{.Tag}}' | awk 'tolower($0) ~ /openeuler-24\.03-lts-sp4/ {print; exit}')"
    if [[ -z "${image_name}" ]]; then
        if [[ ! -s "${image_archive}" ]]; then
            log_message "WARNING: openEuler container image archive is missing: ${image_archive}; skipping container RPM prefetch"
            return 0
        fi
        log_message "loading openEuler container image for RPM prefetch: ${image_archive}"
        load_output="$(docker load --input "${image_archive}")" || {
            log_message "ERROR: cannot load the openEuler container image for RPM prefetch"
            return 30
        }
        image_name="$(printf '%s\n' "${load_output}" | sed -nE 's/^Loaded image( ID)?: (.+)$/\2/p' | tail -n 1)"
    fi
    if [[ -z "${image_name}" ]]; then
        log_message "ERROR: cannot determine the loaded openEuler image name for RPM prefetch"
        return 30
    fi
    if [[ "${rpms_ready}" -eq 0 ]]; then
        [[ -z "${PERF_PROXY:-}" ]] || proxy_option="--setopt=proxy=${PERF_PROXY}"
        dnf_command="sed -i -e '/^meta/ s/^/#/' -e 's|repo.openeuler.org|repo.huaweicloud.com/openeuler|g' /etc/yum.repos.d/openEuler.repo && dnf install -y --downloadonly --downloaddir=/out ${proxy_option} --setopt=install_weak_deps=False libaio numactl-libs"
        log_message "prefetching container runtime RPMs into ${rpm_dir} using ${image_name}"
        if ! docker run --rm --network=host --user 0 \
            --mount "type=bind,source=${rpm_dir},target=/out" \
            "${image_name}" sh -c "${dnf_command}"; then
            log_message "WARNING: dnf download-only failed; the container runtime RPMs will be fetched at start"
            return 0
        fi
        if ! compgen -G "${rpm_dir}/libaio-*oe2403sp4*.rpm" >/dev/null || \
           ! compgen -G "${rpm_dir}/numactl-libs-*oe2403sp4*.rpm" >/dev/null; then
            log_message "WARNING: prefetched RPM directory does not contain libaio and numactl-libs; the start stage may use the network"
            return 0
        fi
    fi
    log_message "verifying the prefetched container RPMs install with the network disabled"
    docker run --rm --network=none --user 0 \
        --mount "type=bind,source=${rpm_dir},target=/out,readonly" \
        "${image_name}" sh -c \
        "dnf --disablerepo='*' --setopt=install_weak_deps=False --setopt=tsflags=noscripts install -y /out/*.rpm && ldconfig" || {
        log_message "ERROR: prefetched container RPMs cannot be installed offline"
        return 30
    }
    log_message "prefetched container RPMs: ${rpm_dir}"
}

main() {
    if [[ "${EXPECTED_ARCH}" != "${MYSQL_OPTIMIZED_ARCH}" ]]; then
        log_message "NOTICE: offline prefetch targets ${MYSQL_OPTIMIZED_ARCH} only; skipping for ${EXPECTED_ARCH}"
        return 0
    fi
    if ! mkdir -p "${MYSQL_OFFLINE_DIR}"; then
        log_message "ERROR: cannot create the offline dependency directory ${MYSQL_OFFLINE_DIR}"
        return 30
    fi
    log_message "prefetching MySQL optimized dependencies into ${MYSQL_OFFLINE_DIR}"

    prefetch_archive "${MYSQL_OPTIMIZED_SOURCE_ARCHIVE}" \
        "${MYSQL_OPTIMIZED_SOURCE_URL}" "${MYSQL_OPTIMIZED_SOURCE_FALLBACK_URL}" || return $?
    prefetch_archive "${MYSQL_OPTIMIZED_COMPILER_ARCHIVE}" \
        "${MYSQL_OPTIMIZED_COMPILER_URL}" || return $?
    prefetch_archive "${MYSQL_OPTIMIZED_BOOST_ARCHIVE}" \
        "${MYSQL_OPTIMIZED_BOOST_URL}" "${MYSQL_OPTIMIZED_BOOST_FALLBACK_URL}" || return $?
    prefetch_container_rpms || return $?
    prefetch_afot || return $?
    prefetch_sysbench || return $?
    prefetch_luajit || return $?
    log_message "all offline dependencies are ready under ${MYSQL_OFFLINE_DIR}"
}

main "$@"
