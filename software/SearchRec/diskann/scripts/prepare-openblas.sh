#!/usr/bin/env bash
# The Kunpeng DiskANN patch expects OpenBLAS under /opt/OpenBLAS.  openEuler
# ships the headers and libraries in the normal system paths, so expose them
# through a symlink farm instead of rebuilding OpenBLAS inside every run.
set -euo pipefail

mkdir -p /opt/OpenBLAS/include /opt/OpenBLAS/lib

include_dir=/usr/include/openblas
if [[ ! -f "${include_dir}/cblas.h" ]]; then
    include_dir=/usr/include
fi
shopt -s nullglob
for header in "${include_dir}"/*.h; do
    ln -sf "${header}" "/opt/OpenBLAS/include/$(basename "${header}")"
done
shopt -u nullglob
[[ -f /opt/OpenBLAS/include/cblas.h ]] || {
    echo "[diskann] ERROR: cblas.h is missing after installing openblas-devel" >&2
    exit 1
}

shopt -s nullglob
libraries=(/usr/lib64/libopenblas.so*)
shopt -u nullglob
[[ "${#libraries[@]}" -gt 0 ]] || {
    echo "[diskann] ERROR: libopenblas is missing after installing openblas-devel" >&2
    exit 1
}
for library in "${libraries[@]}"; do
    ln -sf "${library}" "/opt/OpenBLAS/lib/$(basename "${library}")"
done
[[ -e /opt/OpenBLAS/lib/libopenblas.so ]] || {
    echo "[diskann] ERROR: /opt/OpenBLAS/lib/libopenblas.so is missing" >&2
    exit 1
}

# Upstream's non-FAST_DISKANN path includes <mkl.h> for one thread-setting call.
# The x86_64 functional smoke build uses that path; provide a tiny compatibility
# header so the same source compiles against OpenBLAS instead of Intel MKL.
cat > /opt/OpenBLAS/include/mkl.h <<'EOF'
#ifndef DISKANN_OPENBLAS_MKL_COMPAT_H
#define DISKANN_OPENBLAS_MKL_COMPAT_H
#include <cblas.h>
#include <lapacke.h>
#include <omp.h>
typedef int MKL_INT;
static inline void mkl_set_num_threads(int threads) { omp_set_num_threads(threads); }
#endif
EOF

if [[ "$(uname -m)" == "x86_64" ]]; then
    # The x86_64 functional smoke path still asks CMake for Intel MKL names.
    for name in libmkl_intel_ilp64.so libmkl_intel_thread.so libmkl_core.so libmkl_def.so; do
        ln -sf /opt/OpenBLAS/lib/libopenblas.so "/opt/OpenBLAS/lib/${name}"
    done
    gomp_library="$(find /usr/lib/gcc -name 'libgomp.so' 2>/dev/null | head -n 1)"
    [[ -n "${gomp_library}" ]] || {
        echo "[diskann] ERROR: libgomp.so is missing" >&2
        exit 1
    }
    ln -sf "${gomp_library}" /opt/OpenBLAS/lib/libiomp5.so
fi

echo "[diskann] OpenBLAS compatibility tree ready at /opt/OpenBLAS"
