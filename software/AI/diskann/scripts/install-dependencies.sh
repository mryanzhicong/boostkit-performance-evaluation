#!/usr/bin/env bash
# Install DiskANN build dependencies inside the private openEuler container.
set -euo pipefail

if [[ -x /usr/bin/dnf ]]; then
    dnf_bin=/usr/bin/dnf
else
    dnf_bin="$(command -v dnf)"
fi

packages=(
    cmake gcc gcc-c++ make patch tar gzip curl which diffutils findutils
    libaio-devel boost-devel boost-program-options
    gperftools-devel liburing-devel openblas-devel lapack-devel
    python3 python3-h5py
)

echo "[diskann] installing: ${packages[*]}"
"${dnf_bin}" install -y --setopt=install_weak_deps=False "${packages[@]}"

for command in cmake g++ make patch python3; do
    command -v "${command}" >/dev/null 2>&1 || {
        echo "[diskann] ERROR: required command is unavailable after install: ${command}" >&2
        exit 1
    }
done
python3 -c 'import h5py, numpy; print("[diskann] h5py", h5py.__version__, "numpy", numpy.__version__)'
