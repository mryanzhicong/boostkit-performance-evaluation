#!/usr/bin/env bash
# Stop the storage daemon, wipe its data directory and start it again so the
# next benchmark starts from an empty disk.  Used between benchmarks because the
# default workload can write several GB and the runner disk is small.
set -euo pipefail

container="${1:?container name required}"
conf_dir="${2:?config directory required}"
data_dir="${3:?data directory required}"

docker exec "$container" env "CONF_DIR=${conf_dir}" "DATA_DIR=${data_dir}" bash -c '
    set -u
    fdfs_storaged "${CONF_DIR}/storage.conf" stop >/dev/null 2>&1 || true
    kill $(pgrep -x fdfs_storaged) 2>/dev/null || true
    sleep 1
    rm -rf "${DATA_DIR}/data"
    fdfs_storaged "${CONF_DIR}/storage.conf" start
    for _ in $(seq 1 120); do
        fdfs_monitor "${CONF_DIR}/client.conf" 2>/dev/null | grep -q ACTIVE && exit 0
        sleep 1
    done
    echo "storage did not become ACTIVE after the reset" >&2
    exit 1
'
