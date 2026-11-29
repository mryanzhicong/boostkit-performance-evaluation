#!/usr/bin/env bash
# Build the pinned pgbench client on the host from the same official PostgreSQL
# source archive that the container uses for the server.
#
# The measured client has to run on the host: running it inside the 8 CPU
# container would make the benchmark contend with its own server for the cgroup
# quota.  Only libpq and pgbench are compiled, and every optional dependency
# (readline/zlib/ICU/LLVM/TLS) is disabled so that the host needs nothing but a C
# compiler and make.
set -euo pipefail

client_source_dir="${1:?usage: prepare_pgbench.sh <client-source-dir> <prefix> <archive>}"
client_prefix="${2:?usage: prepare_pgbench.sh <client-source-dir> <prefix> <archive>}"
source_archive="${3:?usage: prepare_pgbench.sh <client-source-dir> <prefix> <archive>}"
jobs="${PGBENCH_BUILD_JOBS:-$(nproc 2>/dev/null || echo 4)}"
pgbench_bin="${client_prefix}/bin/pgbench"
version_marker="${client_prefix}/.pgbench-version"

configure_flags=(
    --without-readline
    --without-zlib
    --without-icu
    --without-llvm
    --without-lz4
    --without-zstd
    --without-openssl
    --without-gssapi
    --without-ldap
    --without-pam
    --without-systemd
    --without-selinux
)

log_message() {
    printf '[postgresql] [%s] %s\n' "$(TZ=UTC-8 date '+%F %T')" "$*"
}

if [[ -x "${pgbench_bin}" && -f "${version_marker}" ]]; then
    if [[ "$(cat "${version_marker}")" == "${SOFTWARE_VERSION:-18.7}" ]]; then
        log_message "reusing the pinned host pgbench client: ${pgbench_bin}"
        LD_LIBRARY_PATH="${client_prefix}/lib" "${pgbench_bin}" --version | sed 's/^/pgbench: /'
        exit 0
    fi
    log_message "WARNING: existing host pgbench client does not match the requested version, rebuilding"
fi

[[ -s "${source_archive}" ]] || {
    log_message "ERROR: PostgreSQL source archive is missing: ${source_archive}"
    exit 30
}

if [[ ! -f "${client_source_dir}/configure" ]]; then
    rm -rf -- "${client_source_dir}"
    mkdir -p "${client_source_dir}"
    log_message "extracting PostgreSQL client sources: ${source_archive}"
    tar -xjf "${source_archive}" -C "${client_source_dir}" --strip-components=1
fi

rm -rf -- "${client_prefix}"
mkdir -p "${client_prefix}"
log_message "configuring the host pgbench client build"
(
    cd "${client_source_dir}"
    ./configure --prefix="${client_prefix}" "${configure_flags[@]}"
) > "${client_prefix}/configure.log" 2>&1 || {
    log_message "ERROR: host pgbench configure failed (see ${client_prefix}/configure.log)"
    exit 30
}

for target in src/interfaces/libpq src/common src/port src/bin/pgbench; do
    log_message "building ${target} for the host pgbench client"
    if ! make -C "${client_source_dir}/${target}" -j "${jobs}" >> "${client_prefix}/make.log" 2>&1; then
        log_message "ERROR: host pgbench build failed for ${target} (see ${client_prefix}/make.log)"
        exit 30
    fi
done

mkdir -p "${client_prefix}/bin" "${client_prefix}/lib"
install -m 0755 "${client_source_dir}/src/bin/pgbench/pgbench" "${pgbench_bin}"
find "${client_source_dir}/src/interfaces/libpq" -maxdepth 1 -name 'libpq.so*' \
    -exec cp -a {} "${client_prefix}/lib/" \;
# cp -a keeps the upstream soname symlinks intact; recreating libpq.so.5 by hand
# can turn it into a self-referential link when find lists the symlink first.
if [[ ! -e "${client_prefix}/lib/libpq.so.5" ]]; then
    log_message "ERROR: the host pgbench client is missing libpq.so.5 in ${client_prefix}/lib"
    ls -l "${client_prefix}/lib" >&2 || true
    exit 30
fi

if ! LD_LIBRARY_PATH="${client_prefix}/lib" "${pgbench_bin}" --version > "${client_prefix}/pgbench-version.txt" 2>&1; then
    log_message "ERROR: the freshly built host pgbench client does not run"
    cat "${client_prefix}/pgbench-version.txt" >&2 || true
    exit 30
fi
printf '%s\n' "${SOFTWARE_VERSION:-18.7}" > "${version_marker}"
log_message "host pgbench client is ready: $(cat "${client_prefix}/pgbench-version.txt")"
