#!/usr/bin/env bash
# Shared build-container provisioning for the velox case.
#
# Both the base builder and the optimized builder need the same private openEuler
# container: the image archive is loaded once, the repositories are pointed at the
# Huawei mirror, the proxy CA is installed and the package set is installed with a
# retry budget.  Only the package list differs (the optimized builder compiles the
# tuning sources, so it needs git/cmake/java/maven), which is what the profile
# argument selects.  Keeping one implementation means a fix to the container
# plumbing cannot silently apply to one variant only.
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

# Packages every stage of this case needs: the framework that drives the queries,
# plus the extra libraries the centos_7 x86_64 bundle links from the distribution.
velox_base_packages() {
    local -a packages=(
        python3 mariadb-server mariadb procps-ng util-linux coreutils findutils
        tar gzip unzip hostname shadow libaio openssl-libs zlib snappy which make gcc
        gcc-c++ abseil-cpp libicu libsodium double-conversion
    )
    [[ "$EXPECTED_ARCH" == "x86_64" ]] && packages+=(
        boost-atomic boost-context boost-filesystem boost-program-options
        boost-regex boost-system boost-thread libdwarf cmake
    )
    printf '%s\n' "${packages[@]}"
}

# Toolchain for building Velox and Gluten from source inside the container.  The
# third-party archives the velox tarball profile expects are compiled from source,
# so the autotools/libtool/bison/flex set is required even though the resulting
# libraries are static.
velox_build_packages() {
    cat <<'EOF'
git cmake ninja-build ccache autoconf automake libtool bison flex patch zip
unzip tar xz bzip2-devel zlib-devel openssl-devel libicu-devel libevent-devel
re2-devel libzstd-devel lz4-devel lzo-devel snappy-devel
double-conversion-devel libdwarf-devel elfutils-libelf-devel libsodium-devel
libunwind-devel numactl-devel libcurl-devel boost-devel
java-11-openjdk-devel maven
EOF
}

# provision_velox_build_container [base|optimized]
#
# Requires initialize_runtime/require_velox_docker to have run.  The image is
# loaded, the container is started with the documented mounts (no host network:
# the Hadoop deployment names its single node server1) and the packages are
# installed.  Returns 30 on image/package problems so the stage maps to a build
# failure, exactly like before.
provision_velox_build_container() {
    local profile="${1:-base}" packages retry_attempt status=1
    prepare_velox_container_image || return 30
    if docker container inspect "$VELOX_CONTAINER" >/dev/null 2>&1; then
        echo 'Container already exists'
        return 30
    fi
    local -a proxy=() mounts=()
    # A pre-staged RPM repository turns the package step into an offline install:
    # the host copy carries the whole dependency closure of every package below.
    local staged_rpms="${VELOX_STAGED_RPMS:-}"
    if [[ -n "$staged_rpms" && -d "$staged_rpms/repodata" ]]; then
        mounts+=("--mount" "type=bind,source=$staged_rpms,target=/staged-rpms,readonly")
    else
        staged_rpms=""
    fi
    if [[ -n "${PERF_PROXY:-}" ]]; then
        proxy=(-e "http_proxy=$PERF_PROXY" -e "https_proxy=$PERF_PROXY")
        if [[ -d "${VELOX_CA_ANCHORS_DIR:-}" ]]; then
            mounts+=(--mount type=bind,source="${VELOX_CA_ANCHORS_DIR}",target=/etc/pki/ca-trust/source/anchors,readonly)
        else
            log_message "WARN: proxy CA directory is missing (${VELOX_CA_ANCHORS_DIR:-unset}); starting without it"
        fi
    fi
    # The tuned build resolves Maven artifacts (Arrow 15.0.0, the Gluten bundle's
    # dependency set) on every fresh container.  Reuse a host-side repository when
    # one was pre-populated, so a run does not depend on the registry staying up.
    if [[ "$profile" == optimized ]]; then
        local m2="${VELOX_MAVEN_CACHE_DIR:-/home/runner/software/velox/m2}"
        mkdir -p "$m2"
        mounts+=("--mount" "type=bind,source=$m2,target=/root/.m2")
    fi
    # Pinned git bundles are read by the recipe *inside* the container, so mount
    # their host directory instead of relying on a network clone there.
    local staged_src="${VELOX_STAGED_SRC:-}"
    if [[ -n "$staged_src" && -d "$staged_src" ]]; then
        mounts+=("--mount" "type=bind,source=$staged_src,target=/staged-sources,readonly")
    else
        staged_src=""
    fi
    # The Hadoop deployment names its single node server1, so the container gets a
    # dedicated bridge address and hostname instead of the host network namespace.
    # The registry image declares USER jenkins; every stage here provisions
    # packages and service accounts inside the container as root.
    docker run --detach --user root --name "$VELOX_CONTAINER" --hostname server1 --network bridge \
        --label "boostkit.velox.run-id=$PERF_RUN_ID" \
        --ulimit "nofile=1048576:1048576" \
        --mount "type=bind,source=$PERF_WORK_DIR,target=$PERF_WORK_DIR" \
        --mount "type=bind,source=$RESULTS_DIR,target=$RESULTS_DIR" \
        --mount "type=bind,source=$SCRIPT_DIR,target=$SCRIPT_DIR,readonly" \
        "${mounts[@]}" "${proxy[@]}" "$VELOX_CONTAINER_IMAGE" sleep infinity >/dev/null || return 30
    if [[ -n "${PERF_PROXY:-}" ]]; then
        docker exec "$VELOX_CONTAINER" update-ca-trust extract || return 30
    fi
    docker exec "$VELOX_CONTAINER" bash -c 'sed -i \
        -e "/^meta/ s/^/#/" -e "s,repo.openeuler.org,repo.huaweicloud.com/openeuler,g" \
        /etc/yum.repos.d/openEuler.repo 2>/dev/null || true'
    packages="$(velox_base_packages)"
    case "$profile" in
        base) ;;
        optimized) packages="$packages
$(velox_build_packages)" ;;
        *) echo "ERROR: unknown build profile: $profile" >&2; return 30 ;;
    esac
    # The runner sits behind a flaky resolver: give dnf its own retry budget and
    # re-drive the whole transaction a few times before declaring the build failed.
    local attempt=1
    if [[ -n "$staged_rpms" ]]; then
        docker exec "$VELOX_CONTAINER" bash -c 'cat > /etc/yum.repos.d/velox-staged.repo <<REPO
[velox-staged]
name=velox pre-staged packages
baseurl=file:///staged-rpms
enabled=1
gpgcheck=0
REPO' || return 30
        log_message 'installing from the pre-staged RPM repository (no network)'
    fi
    local -a repo_opts=()
    # The staged closure is built from the newest openEuler 24.03 SP release,
    # so it must be allowed to replace the base image's older SP packages
    # (python3-devel and friends) instead of failing the transaction.
    [[ -n "$staged_rpms" ]] && repo_opts=(--disablerepo='*' --enablerepo=velox-staged --allowerasing)
    while (( attempt <= 5 )); do
        # shellcheck disable=SC2086  # the package list is newline separated on purpose
        if docker exec "$VELOX_CONTAINER" dnf install -y \
            --setopt=retries=5 --setopt=timeout=60 --setopt=minrate=1000 \
            "${repo_opts[@]}" $packages; then
            status=0
            break
        fi
        echo "[velox] dnf install attempt ${attempt} failed, retrying in 15s" >&2
        attempt=$(( attempt + 1 ))
        sleep 15
    done
    (( status == 0 )) || return 30
    docker image inspect --format '{{json .}}' "$VELOX_CONTAINER_IMAGE" > "$RESULTS_DIR/container-image.json"
}
