#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"
build_velox_base() {
    initialize_runtime || return $?
    [[ "$(uname -m)" == "$EXPECTED_ARCH" ]] || return 20
    require_velox_docker || return 30
    python3 "$SCRIPT_DIR/scripts/assets.py" preflight || return 30
    python3 "$SCRIPT_DIR/scripts/assets.py" download || return 30
    prepare_velox_container_image || return 30
    docker container inspect "$VELOX_CONTAINER" >/dev/null 2>&1 && { echo 'Container already exists'; return 30; }
    local -a proxy=() mounts=()
    if [[ -n "${PERF_PROXY:-}" ]]; then
        proxy=(-e "http_proxy=$PERF_PROXY" -e "https_proxy=$PERF_PROXY")
        mounts=(--mount type=bind,source=${VELOX_CA_ANCHORS_DIR},target=/etc/pki/ca-trust/source/anchors,readonly)
    fi
    # The Hadoop deployment names its single node server1, so the container gets a
    # dedicated bridge address and hostname instead of the host network namespace.
    docker run --detach --name "$VELOX_CONTAINER" --hostname server1 --network bridge \
        --label "boostkit.velox.run-id=$PERF_RUN_ID" \
        --ulimit "nofile=1048576:1048576" \
        --mount "type=bind,source=$PERF_WORK_DIR,target=$PERF_WORK_DIR" \
        --mount "type=bind,source=$RESULTS_DIR,target=$RESULTS_DIR" \
        --mount "type=bind,source=$SCRIPT_DIR,target=$SCRIPT_DIR,readonly" \
        "${mounts[@]}" "${proxy[@]}" "$VELOX_CONTAINER_IMAGE" sleep infinity >/dev/null || return 30
    if [[ -n "${PERF_PROXY:-}" ]]; then
        docker exec "$VELOX_CONTAINER" update-ca-trust extract || return 30
    fi
    docker exec "$VELOX_CONTAINER" sed -i \
        -e '/^meta/ s/^/#/' -e 's,repo.openeuler.org,repo.huaweicloud.com/openeuler,g' \
        /etc/yum.repos.d/openEuler.repo || return 30
    # The runner sits behind a flaky resolver: give dnf its own retry budget and
    # re-drive the whole transaction a few times before declaring the build failed.
    # The centos_7 x86_64 bundle links the distribution Boost 1.83 and libdwarf
    # 0.9, and the three dependencies openEuler does not package at all are
    # compiled with cmake inside the container, so only that architecture needs
    # the extra transaction.
    local -a extra_packages=()
    [[ "$EXPECTED_ARCH" == "x86_64" ]] && extra_packages=(
        boost-atomic boost-context boost-filesystem boost-program-options
        boost-regex boost-system boost-thread libdwarf cmake)
    local attempt=1 status=1
    while (( attempt <= 5 )); do
        if docker exec "$VELOX_CONTAINER" dnf install -y \
            --setopt=retries=5 --setopt=timeout=60 --setopt=minrate=1000 \
            python3 mariadb-server mariadb procps-ng util-linux coreutils findutils \
            tar gzip unzip hostname shadow libaio openssl-libs zlib snappy which make gcc \
            gcc-c++ abseil-cpp libicu libsodium double-conversion "${extra_packages[@]}"; then
            status=0
            break
        fi
        echo "[velox] dnf install attempt ${attempt} failed, retrying in 15s" >&2
        attempt=$(( attempt + 1 ))
        sleep 15
    done
    (( status == 0 )) || return 30
    docker image inspect --format '{{json .}}' "$VELOX_CONTAINER_IMAGE" > "$RESULTS_DIR/container-image.json"
    container_exec install || return 30
}
