#!/usr/bin/env bash
# Optimized (Kunpeng) variant for OceanBase 4.2.5.6.
#
# The base variant deploys the official oceanbase-ce RPM.  The optimized variant
# compiles the observer from the upstream v4.2.5_CE_BP6 source with the four
# BoostKit Kunpeng patches applied, then deploys the same private OBD demo
# cluster as the base variant and replaces the deployed observer binary with the
# patched build before the MySQL test tenant is created.  The start/test/stop
# stages stay shared, so both variants run the same Sysbench matrix.

source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"
source "${SCRIPT_DIR}/scripts/builders/base.sh"

OB_SOURCE_REPOSITORY="https://github.com/oceanbase/oceanbase.git"
OB_SOURCE_TAG="v4.2.5_CE_BP6"
OB_SOURCE_COMMIT="69711158c2c965d735f9513257aaccab8b921834"
OB_PATCH_DIR="${SCRIPT_DIR}/patches"
OB_PATCH_MANIFEST="${OB_PATCH_DIR}/SHA256SUMS"
# Scenario tuning from the ApplySrv guide: the MySQL test tenant runs with the
# documented scenario factor 1.0, which is the only way the third patch takes effect.
OB_LOG_APPLY_THREAD_FACTOR="1"
OB_BUILD_REQUIRED_COMMANDS=(git wget tar gzip cpio rpm2cpio which patch sha256sum python3 make gcc g++ ar ld)
OB_BUILD_EXTRA_DISK_BYTES=$((96 * 1024 * 1024 * 1024))

oceanbase_build_log_dir() {
    mkdir -p "${RESULTS_DIR}/build"
    printf '%s\n' "${RESULTS_DIR}/build"
}

# The optimized build keeps the same 672 GiB fixed deployment footprint as the
# base variant (512G data file, 128G log disk, 32G reserve) and additionally
# needs room for the private source tree, the downloaded toolchain and build_rpm.
oceanbase_check_build_space() {
    local available_bytes required_bytes

    available_bytes="$(df -B1 --output=avail -- "${PERF_WORK_DIR}" | awk 'NR == 2 { print $1 }')" || {
        log_message "ERROR: could not check free disk space at ${PERF_WORK_DIR}"
        return 40
    }
    if [[ ! "${available_bytes}" =~ ^[0-9]+$ ]]; then
        log_message "ERROR: invalid free disk space at ${PERF_WORK_DIR}: ${available_bytes:-unknown}"
        return 40
    fi
    required_bytes=$(( (${OB_DATAFILE_SIZE%G} + ${OB_LOG_DISK_SIZE%G} + 32) * 1024 * 1024 * 1024 + OB_BUILD_EXTRA_DISK_BYTES ))
    if (( available_bytes < required_bytes )); then
        log_message "ERROR: ${PERF_WORK_DIR} has ${available_bytes} free bytes; the optimized build and the fixed deployment need at least ${required_bytes} bytes"
        return 40
    fi
    log_message "optimized build space check passed: ${available_bytes} free bytes (deployment plus build reserve)"
}

oceanbase_install_build_dependencies() {
    local command_name package
    local -a packages=() dnf_options=()

    for command_name in "${OB_BUILD_REQUIRED_COMMANDS[@]}"; do
        command -v "${command_name}" >/dev/null 2>&1 && continue
        case "${command_name}" in
            gcc) package=gcc ;;
            g++) package=gcc-c++ ;;
            ar|ld) package=binutils ;;
            rpm2cpio) package=rpm ;;
            sha256sum) package=coreutils ;;
            *) package="${command_name}" ;;
        esac
        packages+=("${package}")
    done
    # Headers and runtime libraries the downloaded OceanBase devtoolchain and the
    # observer link step expect from the host.
    packages+=(glibc-devel glibc-headers libstdc++-devel binutils libatomic libaio numactl)
    [[ -z "${PERF_PROXY:-}" ]] || dnf_options+=("--setopt=proxy=${PERF_PROXY}")
    log_message "installing optimized-build packages: ${packages[*]}"
    if [[ "${EUID}" -eq 0 ]]; then
        dnf "${dnf_options[@]}" install -y "${packages[@]}" || return 30
    else
        sudo -n dnf "${dnf_options[@]}" install -y "${packages[@]}" || return 30
    fi
}

oceanbase_fetch_source() {
    local source_dir="$1" attempt actual_commit
    local -a clone_attempts=(1 2 3)

    if [[ "${source_dir}" != "${PERF_WORK_DIR}/src/oceanbase-"* ]]; then
        log_message "ERROR: refusing to remove unexpected source path: ${source_dir}"
        return 30
    fi
    if [[ -e "${source_dir}" ]]; then
        rm -rf -- "${source_dir}" || return 30
    fi
    mkdir -p "$(dirname "${source_dir}")"
    for attempt in "${clone_attempts[@]}"; do
        log_message "cloning OceanBase ${OB_SOURCE_TAG} into the private work directory (attempt ${attempt}/3)"
        if git clone --quiet --depth 1 --branch "${OB_SOURCE_TAG}" \
                "${OB_SOURCE_REPOSITORY}" "${source_dir}"; then
            break
        fi
        rm -rf -- "${source_dir}"
        sleep 10
    done
    if [[ ! -d "${source_dir}/.git" ]]; then
        log_message "ERROR: could not clone ${OB_SOURCE_REPOSITORY} at ${OB_SOURCE_TAG}"
        return 30
    fi
    actual_commit="$(git -C "${source_dir}" rev-parse HEAD)" || return 30
    if [[ "${actual_commit}" != "${OB_SOURCE_COMMIT}" ]]; then
        log_message "ERROR: ${OB_SOURCE_TAG} resolved to ${actual_commit}, expected ${OB_SOURCE_COMMIT}"
        return 30
    fi
    log_message "${OB_SOURCE_TAG} checked out at ${actual_commit}"
}

oceanbase_verify_patches() {
    local line patch_name

    if [[ ! -s "${OB_PATCH_MANIFEST}" ]]; then
        log_message "ERROR: missing BoostKit patch manifest: ${OB_PATCH_MANIFEST}"
        return 30
    fi
    while IFS= read -r line; do
        [[ -n "${line//[[:space:]]/}" ]] || continue
        patch_name="$(printf '%s\n' "${line}" | awk '{print $2}')"
        if [[ -z "${patch_name}" || ! -s "${OB_PATCH_DIR}/${patch_name}" ]]; then
            log_message "ERROR: patch listed in the manifest is missing: ${patch_name:-<empty>}"
            return 30
        fi
    done < "${OB_PATCH_MANIFEST}"
    ( cd "${OB_PATCH_DIR}" && sha256sum -c "${OB_PATCH_MANIFEST}" >/dev/null ) || {
        log_message "ERROR: BoostKit patch checksum verification failed"
        return 30
    }
    log_message "all BoostKit patches match ${OB_PATCH_MANIFEST}"
}

oceanbase_apply_patches() {
    local source_dir="$1" line patch_name
    local -a patch_names=()

    while IFS= read -r line; do
        [[ -n "${line//[[:space:]]/}" ]] || continue
        patch_names+=("$(printf '%s\n' "${line}" | awk '{print $2}')")
    done < "${OB_PATCH_MANIFEST}"
    for patch_name in "${patch_names[@]}"; do
        if ! ( cd "${source_dir}" && git apply --check "${OB_PATCH_DIR}/${patch_name}" ); then
            log_message "ERROR: ${patch_name} does not apply cleanly to ${OB_SOURCE_TAG}"
            return 30
        fi
        ( cd "${source_dir}" && git apply --whitespace=nowarn "${OB_PATCH_DIR}/${patch_name}" ) || {
            log_message "ERROR: applying ${patch_name} failed"
            return 30
        }
        log_message "applied ${patch_name}"
    done
    (
        cd "${source_dir}" && git add -A && git diff --cached --stat
    ) > "${RESULTS_DIR}/optimized-source-diffstat.txt" || return 30
    {
        git -C "${source_dir}" rev-parse HEAD
        git -C "${source_dir}" rev-parse --abbrev-ref HEAD
    } > "${RESULTS_DIR}/optimized-source-commit.txt" || return 30
    log_message "patch application recorded in optimized-source-diffstat.txt"
}

# cmake/script/bitcode_to_elfobj ships a Python 2 shebang and relies on
# subprocess text mode.  Only this private build copy is adjusted; the measured
# observer sources and build flags are untouched.  The change is required on
# hosts where /usr/bin/python is absent or resolves to Python 3.
oceanbase_prepare_build_scripts() {
    local source_dir="$1" script

    script="${source_dir}/cmake/script/bitcode_to_elfobj"
    if [[ ! -f "${script}" ]]; then
        log_message "ERROR: expected build helper is missing: ${script}"
        return 30
    fi
    python3 - "${script}" <<'PY'
import sys
from pathlib import Path

path = Path(sys.argv[1])
text = path.read_text(encoding="utf-8")
text = text.replace("#!/usr/bin/python", "#!/usr/bin/env python3", 1)
text = text.replace(
    "close_fds=True)",
    "close_fds=True,\n                          universal_newlines=True)",
    1,
)
text = text.replace("if data == b'':", "if data == '':", 1)
path.write_text(text, encoding="utf-8")
PY
    python3 - "${script}" <<'PY'
import sys

source = open(sys.argv[1], encoding="utf-8").read()
compile(source, sys.argv[1], "exec")
PY
    "${script}" --help >/dev/null 2>&1 || {
        log_message "ERROR: the Python 3 build helper cannot start"
        return 30
    }
    log_message "build helper cmake/script/bitcode_to_elfobj is Python 3 compatible"
}

oceanbase_compile_observer() {
    local source_dir="$1" build_log observer

    build_log="${PERF_WORK_DIR}/observer-build.log"
    log_message "compiling observer from ${OB_SOURCE_TAG} with the RPM-mode (RelWithDebInfo) flags"
    if ! { ( cd "${source_dir}" && bash build.sh rpm --init --make ) 2>&1 | tee "${build_log}"; }; then
        tail -n 20000 "${build_log}" > "${RESULTS_DIR}/compile-failure.log" || true
        log_message "ERROR: observer compilation failed; the log tail is in compile-failure.log"
        return 30
    fi
    tail -n 400 "${build_log}" > "${RESULTS_DIR}/compile-summary.log" || true
    observer="${source_dir}/build_rpm/src/observer/observer"
    if [[ ! -x "${observer}" ]]; then
        log_message "ERROR: compilation finished without ${observer}"
        return 30
    fi
    log_message "compiled observer is ${observer}"
}

oceanbase_stage_observer() {
    local source_dir="$1" observer staged version sha

    observer="${source_dir}/build_rpm/src/observer/observer"
    staged="${PERF_WORK_DIR}/optimized/observer"
    mkdir -p "${PERF_WORK_DIR}/optimized" || return 30
    cp -f -- "${observer}" "${staged}" || return 30
    chmod 0755 "${staged}" || return 30
    version="$("${staged}" -V 2>&1 || true)"
    printf '%s\n' "${version}" > "${RESULTS_DIR}/optimized-observer-version.txt" || return 30
    if [[ "${version}" != *"${SOFTWARE_VERSION}"* ]]; then
        log_message "ERROR: built observer reports ${version:-unknown}, expected ${SOFTWARE_VERSION}"
        return 30
    fi
    sha="$(sha256sum "${staged}" | cut -d' ' -f1)" || return 30
    printf '%s  observer\n' "${sha}" > "${PERF_WORK_DIR}/optimized/observer.sha256" || return 30
    cp -f -- "${PERF_WORK_DIR}/optimized/observer.sha256" "${RESULTS_DIR}/optimized-observer.sha256" || return 30
    log_message "built observer verified: ${version} sha256=${sha}"
}

# The observer binary is already copied to the work directory, so the
# intermediate build tree can be dropped to give the fixed-size deployment its
# 672 GiB back.  The source tree and deps/3rd stay in place.
oceanbase_reclaim_build_space() {
    local source_dir="$1" build_dir

    build_dir="${source_dir}/build_rpm"
    if [[ "${build_dir}" != "${PERF_WORK_DIR}/src/"* ]]; then
        log_message "ERROR: refusing to remove unexpected build path: ${build_dir}"
        return 30
    fi
    if [[ -d "${build_dir}" ]]; then
        rm -rf -- "${build_dir}" || return 30
        log_message "removed intermediate build directory ${build_dir} before deployment"
    fi
}

oceanbase_restart_with_optimized_observer() {
    local staged deployed expected_sha actual_sha attempt probe

    staged="${PERF_WORK_DIR}/optimized/observer"
    deployed="${OB_DEPLOY_HOME}/oceanbase-ce/bin/observer"
    if [[ ! -s "${staged}" ]]; then
        log_message "ERROR: the patched observer binary is missing from ${staged}"
        return 40
    fi
    if [[ ! -e "${deployed}" ]]; then
        log_message "ERROR: the deployed observer binary is missing from ${deployed}"
        return 40
    fi

    log_message "stopping the private demo cluster before installing the patched observer"
    export OBD_HOME
    if ! obd cluster stop demo 2>&1 | tee "${PERF_WORK_DIR}/obd-stop.log" | redact_diagnostic; then
        collect_deployment_diagnostics "${PERF_WORK_DIR}/obd-deploy.log"
        log_message "ERROR: could not stop the demo cluster"
        return 40
    fi
    for attempt in {1..60}; do
        if ! check_observer_ready && ! check_proxy_ready; then
            break
        fi
        sleep 2
    done
    if check_observer_ready || check_proxy_ready; then
        log_message "ERROR: observer or OBProxy is still reachable after stopping the demo cluster"
        return 40
    fi

    cp -f -- "${staged}" "${deployed}" || return 40
    chmod 0755 "${deployed}" || return 40
    expected_sha="$(sha256sum "${staged}" | cut -d' ' -f1)" || return 40
    actual_sha="$(sha256sum "${deployed}" | cut -d' ' -f1)" || return 40
    if [[ "${actual_sha}" != "${expected_sha}" ]]; then
        log_message "ERROR: deployed observer sha256 ${actual_sha} does not match the built observer ${expected_sha}"
        return 40
    fi

    log_message "starting the demo cluster with the patched observer"
    if ! obd cluster start demo 2>&1 | tee "${PERF_WORK_DIR}/obd-start.log" | redact_diagnostic; then
        collect_deployment_diagnostics "${PERF_WORK_DIR}/obd-deploy.log"
        log_message "ERROR: the demo cluster did not start with the patched observer"
        return 40
    fi
    for attempt in {1..120}; do
        if check_observer_ready; then
            log_message "patched observer ready on ${OB_HOST}:${OB_PORT} (after ${attempt} checks)"
            break
        fi
        sleep 3
    done
    if ! check_observer_ready; then
        collect_deployment_diagnostics "${PERF_WORK_DIR}/obd-deploy.log"
        log_message "ERROR: the patched observer did not become ready on ${OB_HOST}:${OB_PORT}"
        return 40
    fi
    actual_sha="$(sha256sum "${deployed}" | cut -d' ' -f1)" || return 40
    if [[ "${actual_sha}" != "${expected_sha}" ]]; then
        log_message "ERROR: observer binary changed after restart (${actual_sha} != ${expected_sha})"
        return 40
    fi

    # log_apply_thread_factor only exists in the ApplySrv patch, so its presence
    # proves the running observer is the patched build rather than the RPM one.
    probe="$(ob_mysql -N -s -e "SHOW PARAMETERS LIKE 'log_apply_thread_factor'" 2>/dev/null || true)"
    if [[ "${probe}" != *log_apply_thread_factor* ]]; then
        log_message "ERROR: activation probe log_apply_thread_factor is absent; the running observer is not the patched build"
        return 40
    fi
    printf '%s\n' "${probe}" > "${RESULTS_DIR}/optimized-activation-probe.txt" || return 40
    log_message "patched observer is running (sha256 ${expected_sha}); ApplySrv parameter probe passed"
}

# The ApplySrv patch only changes the thread-count calculation when the tenant
# parameter is non-zero.  Base keeps the upstream default (0), so the optimized
# variant sets the documented scenario value on the MySQL test tenant and
# verifies it through the tenant view.
oceanbase_enable_log_apply_factor() {
    local output

    log_message "setting log_apply_thread_factor=${OB_LOG_APPLY_THREAD_FACTOR} for tenant test"
    if ! ob_mysql -e "ALTER SYSTEM SET log_apply_thread_factor = ${OB_LOG_APPLY_THREAD_FACTOR} TENANT = 'test'"; then
        log_message "ERROR: could not set log_apply_thread_factor for the test tenant"
        return 40
    fi
    output="$(ob_mysql -N -s -e "SHOW PARAMETERS LIKE 'log_apply_thread_factor' TENANT = 'test'" 2>/dev/null || true)"
    if [[ "${output}" != *log_apply_thread_factor* ]]; then
        log_message "ERROR: log_apply_thread_factor is not visible for the test tenant"
        return 40
    fi
    printf '%s\n' "${output}" > "${RESULTS_DIR}/optimized-tenant-parameter.txt" || return 40
    log_message "test tenant ApplySrv factor is ${OB_LOG_APPLY_THREAD_FACTOR}"
}

oceanbase_write_build_variant() {
    local staged version

    staged="${PERF_WORK_DIR}/optimized/observer"
    version="$(head -n 1 "${RESULTS_DIR}/optimized-observer-version.txt" 2>/dev/null || true)"
    if [[ ! -s "${staged}" ]]; then
        log_message "ERROR: cannot record the optimized build without the patched observer"
        return 30
    fi
    python3 - "${RESULTS_DIR}/build_variant.json" "${staged}" "${version}" "${OB_PATCH_DIR}" "${OB_LOG_APPLY_THREAD_FACTOR}" <<'PY'
import hashlib
import json
import sys
from pathlib import Path

output, observer, version, patch_dir, apply_factor = sys.argv[1:6]
patches = []
for line in (Path(patch_dir) / "SHA256SUMS").read_text(encoding="utf-8").splitlines():
    fields = line.split()
    if len(fields) == 2:
        patches.append({"file": fields[1], "sha256": fields[0]})
payload = {
    "variant": "optimized",
    "parameters": {"variant": "optimized"},
    "provenance": {
        "source_repository": "https://github.com/oceanbase/oceanbase.git",
        "source_tag": "v4.2.5_CE_BP6",
        "source_commit": "69711158c2c965d735f9513257aaccab8b921834",
        "patches": patches,
        "build_command": "bash build.sh rpm --init --make",
        "build_type": "rpm (RelWithDebInfo, ThinLTO, auto FDO)",
        "observer_sha256": hashlib.sha256(Path(observer).read_bytes()).hexdigest(),
        "observer_version": version.strip(),
        "activation_probe": "SHOW PARAMETERS LIKE 'log_apply_thread_factor' returned the patched parameter",
        "tenant_parameters": {"log_apply_thread_factor": apply_factor},
    },
}
Path(output).write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
PY
    log_message "wrote ${RESULTS_DIR}/build_variant.json with the optimized provenance"
}

# The four BoostKit Kunpeng patches are AArch64-only.  Other targets deploy the
# same official OceanBase CE build the base variant uses and record that the
# tuned code paths are not in effect.
oceanbase_optimized_is_aarch64() {
    local runner
    runner="$(uname -m)"
    case "${runner}" in
        arm64) runner=aarch64 ;;
        amd64) runner=x86_64 ;;
    esac
    [[ "${runner}" == "aarch64" && "${EXPECTED_ARCH}" == "aarch64" ]]
}

oceanbase_optimized_write_stock_variant() {
    mkdir -p "${RESULTS_DIR}" || return 30
    python3 - "${RESULTS_DIR}/build_variant.json" "${EXPECTED_ARCH}" \
        "${SOFTWARE_VERSION}" "${PERF_RUN_ID}" <<'PY'
import json
import sys
from pathlib import Path

output, architecture, version, run_id = sys.argv[1:5]
payload = {
    "variant": "optimized",
    "software": "oceanbase",
    "version": version,
    "architecture": architecture,
    "run_id": run_id,
    "source": {"mode": "upstream-stock"},
    "optimization": {
        "kind": "none-on-this-architecture",
        "tuned_paths_effective": False,
        "reason": (
            "the four BoostKit Kunpeng OceanBase patches are AArch64-only; "
            "x86_64 deploys the official upstream oceanbase-ce build"
        ),
    },
    "parameters": {"variant": "optimized", "patched": False, "log_apply_thread_factor": None},
}
Path(output).write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
PY
    log_message "recorded build variant: optimized (upstream stock build, tuned paths not in effect)"
}

build_oceanbase_optimized() {
    local runner_architecture source_dir

    initialize_runtime || return $?
    runner_architecture="$(uname -m)"
    case "${runner_architecture}" in
        arm64) runner_architecture=aarch64 ;;
        amd64) runner_architecture=x86_64 ;;
    esac
    if [[ "${runner_architecture}" != "${EXPECTED_ARCH}" ]]; then
        log_message "ERROR: expected architecture ${EXPECTED_ARCH}, runner is ${runner_architecture}"
        return 20
    fi
    if ! oceanbase_optimized_is_aarch64; then
        log_message "NOTICE: the four BoostKit Kunpeng OceanBase patches are AArch64-only" \
            "(EXPECTED_ARCH=${EXPECTED_ARCH}, host=${runner_architecture});" \
            "deploying the official upstream OceanBase ${SOFTWARE_VERSION} build for this run"
        build_oceanbase_base || return $?
        oceanbase_optimized_write_stock_variant || return $?
        return 0
    fi
    oceanbase_verify_patches || return $?
    oceanbase_check_build_space || return $?
    oceanbase_install_build_dependencies || return $?

    source_dir="${PERF_WORK_DIR}/src/oceanbase-${SOFTWARE_VERSION}"
    oceanbase_fetch_source "${source_dir}" || return $?
    oceanbase_apply_patches "${source_dir}" || return $?
    oceanbase_prepare_build_scripts "${source_dir}" || return $?
    oceanbase_compile_observer "${source_dir}" || return $?
    oceanbase_stage_observer "${source_dir}" || return $?
    oceanbase_reclaim_build_space "${source_dir}" || return $?

    check_deployment_disk_space || return $?
    install_oceanbase_dependencies || return $?
    prepare_sysbench || return $?
    prepare_oceanbase_packages || return $?
    deploy_oceanbase_demo || return $?
    oceanbase_restart_with_optimized_observer || return $?
    finalize_oceanbase_deployment || return $?
    oceanbase_enable_log_apply_factor || return $?
    oceanbase_write_build_variant || return $?
    log_message "optimized OceanBase ${SOFTWARE_VERSION} build and deployment complete"
}
