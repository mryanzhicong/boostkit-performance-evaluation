#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"
build_hudi_base() {
    initialize_runtime || return $?
    [[ "$(uname -m)" == "$EXPECTED_ARCH" ]] || return 20
    require_hudi_docker || return 30
    python3 "$SCRIPT_DIR/scripts/assets.py" preflight || return 30
    python3 "$SCRIPT_DIR/scripts/assets.py" download || return 30
    prepare_hudi_container_image || return 30
    docker container inspect "$HUDI_CONTAINER" >/dev/null 2>&1 && { echo 'Container already exists'; return 30; }
    local -a proxy=() mounts=()
    if [[ -n "${PERF_PROXY:-}" ]]; then
        proxy=(-e "http_proxy=$PERF_PROXY" -e "https_proxy=$PERF_PROXY")
        mounts=(--mount type=bind,source=/home/runner/software/anchors,target=/etc/pki/ca-trust/source/anchors,readonly)
    fi
    # The Hadoop deployment names its single node server1, so the container gets a
    # dedicated bridge address and hostname instead of the host network namespace.
    docker run --detach --name "$HUDI_CONTAINER" --hostname server1 --network bridge \
        --label "boostkit.hudi.run-id=$PERF_RUN_ID" \
        --ulimit "nofile=1048576:1048576" \
        --mount "type=bind,source=$PERF_WORK_DIR,target=$PERF_WORK_DIR" \
        --mount "type=bind,source=$RESULTS_DIR,target=$RESULTS_DIR" \
        --mount "type=bind,source=$SCRIPT_DIR,target=$SCRIPT_DIR,readonly" \
        "${mounts[@]}" "${proxy[@]}" "$HUDI_CONTAINER_IMAGE" sleep infinity >/dev/null || return 30
    if [[ -n "${PERF_PROXY:-}" ]]; then
        docker exec "$HUDI_CONTAINER" update-ca-trust extract || return 30
    fi
    docker exec "$HUDI_CONTAINER" sed -i \
        -e '/^meta/ s/^/#/' -e 's,repo.openeuler.org,repo.huaweicloud.com/openeuler,g' \
        /etc/yum.repos.d/openEuler.repo || return 30
    docker exec "$HUDI_CONTAINER" dnf install -y python3 mariadb-server mariadb \
        procps-ng util-linux coreutils findutils tar gzip unzip hostname shadow \
        libaio openssl-libs zlib snappy which make gcc || return 30
    docker image inspect --format '{{json .}}' "$HUDI_CONTAINER_IMAGE" > "$RESULTS_DIR/container-image.json"
    container_exec install || return 30
}
