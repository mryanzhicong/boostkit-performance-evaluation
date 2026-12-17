#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

# True only when this run really carries the AArch64 hip12 toolchain.  The
# optimized variant on x86_64 is an explicit upstream-stock fallback and must
# not inject AArch64-only flags or require the hip12 CPU.
rust_optimized_effective() {
    [[ "${PERF_VARIANT}" == "optimized" && "${EXPECTED_ARCH}" == "aarch64" ]]
}

# The optimized variant compiles the benchmark crates for the Kunpeng hip12
# core, so the stage exports RUSTFLAGS globally: container_exec forwards it to
# every command it runs inside the container, and the collector that spawns
# cargo for each benchmark inherits it. The base variant and the x86_64 stock
# fallback export nothing.
export_optimized_rustflags() {
    rust_optimized_effective || return 0
    export RUSTFLAGS="${RUST_OPT_RUSTFLAGS}"
    {
        printf 'RUSTFLAGS=%s\n' "${RUSTFLAGS}"
        printf 'RUST_OPT_RUSTFLAGS=%s\n' "${RUST_OPT_RUSTFLAGS}"
    } > "${RESULTS_DIR}/benchmark-rustflags.env" || return $?
    log_message "exporting RUSTFLAGS globally for the benchmark stage: ${RUSTFLAGS}"
}

# Fail before the long benchmark run when the runner cannot execute the code the
# optimized RUSTFLAGS produce: hip12 enables AArch64 features the collector's
# binaries will really run on, and `-aarch64-expand-ordered-fadd` only exists in
# the patched toolchain. Either problem would otherwise surface only after the
# compile suite.
verify_optimized_target() {
    rust_optimized_effective || return 0
    local evidence="${RESULTS_DIR}/optimized-benchmark-probe.txt"
    container_exec sh -c "export PATH=\"${RUST_HOME}/bin:\$PATH\" && rustc --print target-cpus | grep -qw hip12" || {
        log_message 'ERROR: the optimized toolchain does not know the hip12 CPU'
        return 40
    }
    printf 'fn main() { println!("hip12-ok"); }\n' > "${TMPDIR}/hip12-bench-probe.rs"
    if ! container_exec sh -c \
        "export PATH=\"${RUST_HOME}/bin:\$PATH\" && cd '${TMPDIR}' && \
         rustc ${RUST_OPT_RUSTFLAGS} hip12-bench-probe.rs -o hip12-bench-probe && ./hip12-bench-probe" \
        > "${evidence}" 2>&1; then
        log_message "ERROR: the runner cannot execute code built with RUSTFLAGS='${RUST_OPT_RUSTFLAGS}'; see ${evidence}"
        return 40
    fi
    log_message "optimized RUSTFLAGS probe passed on this runner (${RUST_OPT_RUSTFLAGS}): $(head -n 1 "${evidence}")"
}

run_rust_benchmarks() {
    initialize_runtime || return $?
    check_rust_container || return $?
    container_exec test -x "${COLLECTOR_BIN}" || {
        log_message 'ERROR: collector binary is missing; build stage did not complete'
        return 40
    }
    container_exec rm -f "${RUST_DB}"
    export_optimized_rustflags || return $?
    verify_optimized_target || return $?
    log_message "running upstream rustc-perf compile benchmarks inside the container: ${RUST_COMPILE_CATEGORY} x ${RUST_COMPILE_PROFILES} x ${RUST_COMPILE_SCENARIOS}"
    if ! container_exec sh -c \
        "export PATH=\"${RUST_HOME}/bin:\$PATH\" && cd '${RUSTC_PERF_DIR}' && '${COLLECTOR_BIN}' bench_local '${RUSTC_BIN}' \
            --id '${RUST_BENCH_ID}' --cargo '${CARGO_BIN}' \
            --profiles '${RUST_COMPILE_PROFILES}' --scenarios '${RUST_COMPILE_SCENARIOS}' \
            --category '${RUST_COMPILE_CATEGORY}' --iterations '${RUST_COMPILE_ITERATIONS}' \
            --db '${RUST_DB}'" \
        2>&1 | tee "${RESULTS_DIR}/benchmark_rust_compile.log"; then
        log_message 'ERROR: upstream compile benchmark run failed'
        return 50
    fi
    log_message "running upstream rustc-perf runtime benchmarks inside the container: ${RUST_RUNTIME_ITERATIONS} iterations"
    if ! container_exec sh -c \
        "cd '${RUSTC_PERF_DIR}' && '${COLLECTOR_BIN}' bench_runtime_local '${RUSTC_BIN}' \
            --id '${RUST_BENCH_ID}' --cargo '${CARGO_BIN}' \
            --iterations '${RUST_RUNTIME_ITERATIONS}' --db '${RUST_DB}'" \
        2>&1 | tee "${RESULTS_DIR}/benchmark_rust_runtime.log"; then
        log_message 'ERROR: upstream runtime benchmark run failed'
        return 50
    fi
    container_exec cp -f "${RUST_DB}" "${RESULTS_DIR}/rustc_perf.db" || {
        log_message 'ERROR: cannot copy the rustc-perf database into the result directory'
        return 50
    }
    python3 "${CASE_DIR}/scripts/results/parse_benchmark.py" \
        --results-dir "${RESULTS_DIR}" \
        --database "${RESULTS_DIR}/rustc_perf.db" \
        --compile-benchmarks "${RUSTC_PERF_DIR}/collector/compile-benchmarks" \
        --runtime-log "${RESULTS_DIR}/benchmark_rust_runtime.log" \
        --rustc-version-file "${PERF_WORK_DIR}/rustc-version.txt" \
        --target-triple "${RUST_TARGET_TRIPLE}" \
        --artifact-id "${RUST_BENCH_ID}" || {
        log_message 'ERROR: rustc-perf result parsing failed'
        return 50
    }
}
