#!/usr/bin/env bash
# Single-node Milvus standalone with embedded etcd and local object storage.
set -euo pipefail

export LD_LIBRARY_PATH="/milvus/lib:/opt/openEuler/gcc-toolset-12/root/usr/lib64${LD_LIBRARY_PATH:+:${LD_LIBRARY_PATH}}"
export ETCD_USE_EMBED="${ETCD_USE_EMBED:-true}"
export ETCD_DATA_DIR="${ETCD_DATA_DIR:-/var/lib/milvus/etcd}"
export ETCD_CONFIG_PATH="${ETCD_CONFIG_PATH:-/milvus/configs/advanced/etcd.yaml}"
export COMMON_STORAGE_TYPE="${COMMON_STORAGE_TYPE:-local}"
export LOCAL_STORAGE_PATH="${LOCAL_STORAGE_PATH:-/var/lib/milvus/data}"
export DEPLOY_MODE="${DEPLOY_MODE:-STANDALONE}"

mkdir -p "${ETCD_DATA_DIR}" "${LOCAL_STORAGE_PATH}"
printf '[milvus-container] starting Milvus standalone (embedded etcd, local storage)\n'
exec /milvus/bin/milvus run standalone
