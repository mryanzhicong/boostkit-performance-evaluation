#!/usr/bin/env bash
# ==============================================================================
# A-FOT build_script for the mysql optimized variant.
# ==============================================================================
# A-FOT runs this script for the raw build, both CFGO builds and both BOLT
# builds, so it must always produce a complete, fresh build of the pinned
# Percona Server source at ${MYSQL_INSTALL_PATH}/bin/mysqld.
#
# Two deliberate differences from A-FOT's demo/mysql_scripts/build.sh:
#   * the CMake options the A-FOT guide adds for Percona 8.0.43
#     (-DWITH_TOKUDB=OFF -DWITH_ROCKSDB=OFF -DWITH_AUTHENTICATION_LDAP=OFF
#      -DENABLE_DOWNLOADS=1 -DWITH_COMPONENT_KEYRING_KMIP=OFF);
#   * -DCMAKE_INSTALL_RPATH so the mysqld built with GCC 12.3.1 loads that
#     toolchain's libstdc++/libgcc from the install tree on the runner host and
#     inside the measurement container (the path is bind-mounted unchanged).
#
# A-FOT injects its wrappers through CC/CXX (and PATH) for the CFGO and BOLT
# stages; never hard-code a compiler here or the instrumentation is lost.
set -euo pipefail

# A-FOT calls this script with the task environment; the bootstrap build passes
# an override so the same script can populate a throwaway install prefix.
source "${AFOT_ENV_FILE:-$(dirname "${BASH_SOURCE[0]}")/afot-env.sh}"

: "${MYSQL_SOURCE_PATH:?}" "${MYSQL_INSTALL_PATH:?}" "${BOOST_PATH:?}"

build_directory="${MYSQL_SOURCE_PATH}/gcc_build"
jobs="${MYSQL_BUILD_JOBS:-$(nproc)}"
lto="${MYSQL_WITH_LTO:-1}"
install_rpath="${MYSQL_COMPILER_LIB_DIR:-${MYSQL_INSTALL_PATH}/lib/private}"

printf '[a-fot-build] source=%s\n' "${MYSQL_SOURCE_PATH}"
printf '[a-fot-build] install=%s\n' "${MYSQL_INSTALL_PATH}"
printf '[a-fot-build] boost=%s\n' "${BOOST_PATH}"
printf '[a-fot-build] jobs=%s lto=%s rpath=%s\n' "${jobs}" "${lto}" "${install_rpath}"
printf '[a-fot-build] CC=%s CXX=%s\n' "${CC:-<unset>}" "${CXX:-<unset>}"

rm -rf -- "${build_directory}"
mkdir -p "${build_directory}" "${MYSQL_INSTALL_PATH}"
cd "${build_directory}"

cmake .. \
    -DWITH_BOOST="${BOOST_PATH}" \
    -DWITH_COREDUMPER=OFF \
    -DWITH_EMBEDDED_SERVER=OFF \
    -DWITH_UNIT_TESTS=OFF \
    -DCMAKE_BUILD_TYPE=RelWithDebInfo \
    -DCMAKE_INSTALL_PREFIX="${MYSQL_INSTALL_PATH}" \
    -DCMAKE_INSTALL_RPATH="${install_rpath}" \
    -DWITH_LTO="${lto}" \
    -DWITH_TOKUDB=OFF \
    -DWITH_ROCKSDB=OFF \
    -DWITH_AUTHENTICATION_LDAP=OFF \
    -DENABLE_DOWNLOADS=1 \
    -DWITH_COMPONENT_KEYRING_KMIP=OFF

make -j"${jobs}"
make install -j"${jobs}"

if [[ ! -x "${MYSQL_INSTALL_PATH}/bin/mysqld" ]]; then
    printf '[a-fot-build] ERROR: %s/bin/mysqld was not installed\n' \
        "${MYSQL_INSTALL_PATH}" >&2
    exit 40
fi
printf '[a-fot-build] installed %s\n' \
    "$("${MYSQL_INSTALL_PATH}/bin/mysqld" --version 2>/dev/null || true)"
