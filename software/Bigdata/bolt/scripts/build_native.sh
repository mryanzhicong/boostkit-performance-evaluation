#!/usr/bin/env bash
# Compile Bolt from the upstream source tree inside the task container.
#
# This is the "source acquisition" milestone: it clones bytedance/bolt, installs
# the Clang 22 toolchain and Conan, and builds Bolt in Spark-compatible mode with
# JIT disabled (the JIT pulls an LLVM dependency that is not needed to prove the
# build). The TPC-DS workload still runs on the pinned Gluten bundle; replacing
# that bundle is a later step, see README.md.
set -euo pipefail

WORK="${PERF_WORK_DIR:?PERF_WORK_DIR is required}"
RESULTS="${RESULTS_DIR:?RESULTS_DIR is required}"
ADAPTER="${PERF_ADAPTER_DIR:?PERF_ADAPTER_DIR is required}"

REPO_URL="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["source"]["repository"])' "$ADAPTER/profile.json")"
REPO_REF="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["source"]["ref"])' "$ADAPTER/profile.json")"
LLVM_VERSION="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["source"]["llvm_version"])' "$ADAPTER/profile.json")"

LLVM_PREFIX="/opt/clang-${LLVM_VERSION}"
TARGET_ARCH="$(uname -m)"
case "$TARGET_ARCH" in
    aarch64|arm64) TARGET_ARCH=aarch64 ;;
    x86_64|amd64) TARGET_ARCH=x86_64 ;;
    *) echo "[bolt-source] ERROR: unsupported build architecture: ${TARGET_ARCH}" >&2; exit 1 ;;
esac
if [[ -n "${EXPECTED_ARCH:-}" && "${EXPECTED_ARCH}" != "${TARGET_ARCH}" ]]; then
    echo "[bolt-source] ERROR: container is ${TARGET_ARCH} but the job targets ${EXPECTED_ARCH}" >&2
    exit 1
fi
case "$TARGET_ARCH" in
    aarch64)
        LLVM_NAME="LLVM-${LLVM_VERSION}-Linux-ARM64.tar.xz"
        LLVM_SHA256="805efad2bb91cb4967fa569e0881d10c0f69c04461cf671cccbae19f547acc34"
        CONAN_ARCH=armv8
        ;;
    x86_64)
        LLVM_NAME="LLVM-${LLVM_VERSION}-Linux-X64.tar.xz"
        LLVM_SHA256="df0e1ecf16caf3489a272a5eea4eec9b0d82878f6477fa309504f918a0006384"
        CONAN_ARCH=x86_64
        ;;
esac
SRC="${WORK}/bolt-source"
DOWNLOADS="${WORK}/downloads"
# Reuse a persistent Conan cache to keep built dependencies between runs; the
# default stays inside the per-run work directory.
CONAN_HOME_DIR="${BOLT_CONAN_HOME:-${WORK}/conan-home}"
# Offline dependencies (LLVM tarball, Conan source archives) may be pre-placed
# here; every file is verified against its pinned sha256 before use.
ASSET_DIR="${PERF_ASSET_DIR:-/home/runner/software/bolt/packages}"
export CONAN_HOME="${CONAN_HOME_DIR}"
export PATH="${LLVM_PREFIX}/bin:${PATH}"

say() { printf '[bolt-source] %s\n' "$*"; }
fail() { printf '[bolt-source] ERROR: %s\n' "$*" >&2; exit 1; }
# Missing/incorrect offline dependency: the pipeline reserves exit code 30 for it
# and the message names the absolute path plus the pinned digest to stage.
fail_deps() { printf '[deps] ERROR: %s\n' "$*" >&2; exit 30; }

mkdir -p "$DOWNLOADS" "$CONAN_HOME_DIR" "$RESULTS"

# 1. Build prerequisites that are not part of the Spark runtime install.
say "installing build toolchain packages"
# Domestic mirrors must not go through the flaky evaluation proxy.
export no_proxy="${no_proxy:-localhost,127.0.0.1,::1},gh-proxy.test.osinfra.cn,mirrors.huaweicloud.com,repo.huaweicloud.com,gitcode.com"
export NO_PROXY="$no_proxy"
packages=(git cmake ninja-build python3-pip autoconf automake libtool \
    bison flex perl-IPC-Cmd patch wget xz zlib-devel libcurl-devel \
    openssl-devel lz4-devel zstd-devel libatomic libstdc++-static \
    libquadmath-devel)
if ! dnf install -y "${packages[@]}"; then
    say "bulk package install failed; retrying package by package"
    for package in "${packages[@]}"; do
        dnf install -y "$package" || say "package ${package} is unavailable"
    done
fi
# Wheels cover images whose package names differ from the openEuler defaults.
command -v cmake >/dev/null || python3 -m pip install --no-cache-dir cmake || true
command -v ninja >/dev/null || python3 -m pip install --no-cache-dir ninja || true
command -v cmake >/dev/null || fail "cmake is missing"
command -v ninja >/dev/null || fail "ninja is missing"
command -v git >/dev/null || fail "git is missing"
say "cmake $(cmake --version | head -1) / ninja $(ninja --version)"

# 2. Clang 22 binary toolchain (upstream requires Clang 22; openEuler ships older).
if [[ ! -x "${LLVM_PREFIX}/bin/clang" ]]; then
    name="${LLVM_NAME}"
    tarball="${DOWNLOADS}/${name}"
    release="https://github.com/llvm/llvm-project/releases/download/llvmorg-${LLVM_VERSION}/${name}"
    # Probe every mirror first: the lab mirror is fast, the release CDN is not,
    # and a slow mirror must not silently consume the whole build budget.
    llvm_ready=0
    if [[ -f "${ASSET_DIR}/llvm/${name}" ]] && \
            echo "${LLVM_SHA256}  ${ASSET_DIR}/llvm/${name}" | sha256sum -c - >/dev/null 2>&1; then
        cp -f "${ASSET_DIR}/llvm/${name}" "$tarball"
        printf '[deps] using pre-downloaded %s from %s\n' "$name" "${ASSET_DIR}/llvm"
        llvm_ready=1
    elif [[ -f "${ASSET_DIR}/llvm/${name}" ]]; then
        printf '[deps] WARNING: %s has a different sha256, expected %s; downloading instead\n' \
            "${ASSET_DIR}/llvm/${name}" "$LLVM_SHA256" >&2
    fi
    if [[ "$llvm_ready" -eq 0 ]]; then
        candidates=(
            "https://gh-proxy.test.osinfra.cn/${release}"
            "https://gh-proxy.com/${release}"
            "${release}"
        )
        best=""
        best_speed=0
        for url in "${candidates[@]}"; do
            probe="$(curl -sSL --http1.1 -m 10 -r 0-2097151 -o /dev/null \
                -w '%{http_code} %{speed_download}' "$url" 2>/dev/null || true)"
            code="${probe%% *}"
            speed="${probe##* }"
            say "mirror probe ${url}: ${code:-failed} ${speed:-0} B/s"
            if [[ "${code}" == "200" || "${code}" == "206" ]]; then
                if awk "BEGIN{exit !(${speed:-0} > ${best_speed})}"; then
                    best="$url"
                    best_speed="$speed"
                fi
            fi
        done
        [[ -n "$best" ]] || fail_deps \
            "no LLVM mirror is reachable; stage ${ASSET_DIR}/llvm/${name} with sha256 ${LLVM_SHA256}"
        say "downloading ${name} from ${best} (${best_speed} B/s)"
        printf '[deps] downloading %s from %s\n' "$name" "$best"
        downloaded=0
        for attempt in 1 2 3 4 5 6; do
            if curl -fSL --http1.1 --connect-timeout 20 --max-time 3600 \
                    --continue-at - -o "$tarball" "$best"; then
                downloaded=1
                break
            fi
            say "download interrupted (attempt ${attempt}); resuming"
            sleep 5
        done
        [[ "$downloaded" -eq 1 ]] || fail_deps \
            "cannot download the LLVM ${LLVM_VERSION} toolchain; stage ${ASSET_DIR}/llvm/${name} with sha256 ${LLVM_SHA256}"
    fi
    echo "${LLVM_SHA256}  ${tarball}" | sha256sum -c - >/dev/null 2>&1 || fail_deps \
        "LLVM ${LLVM_VERSION} checksum mismatch; stage ${ASSET_DIR}/llvm/${name} with sha256 ${LLVM_SHA256}"
    mkdir -p "$LLVM_PREFIX"
    tar -xJf "$tarball" -C "$LLVM_PREFIX" --strip-components=1 \
        || fail "cannot extract the LLVM toolchain"
fi
clang --version | head -1
clang --version | head -1 | grep -q "version 22" || fail "unexpected clang version"

# 3. Conan 2 (the repository's package manager).
say "installing Conan"
pip_flags=(--no-cache-dir --disable-pip-version-check)
installed=""
for index in https://mirrors.huaweicloud.com/repository/pypi/simple https://pypi.org/simple; do
    if python3 -m pip install "${pip_flags[@]}" -i "$index" "conan>=2.33,<3" pyyaml; then
        installed=1
        break
    fi
    if python3 -m pip install "${pip_flags[@]}" --break-system-packages -i "$index" "conan>=2.33,<3" pyyaml; then
        installed=1
        break
    fi
done
[[ -n "$installed" ]] || fail "cannot install conan"
# pip installs console scripts into /usr/local/bin, which is not on the container PATH.
export PATH="/usr/local/bin:${HOME}/.local/bin:${PATH}"
command -v conan >/dev/null || fail "conan was installed but is not on PATH"
conan --version

# 4. Upstream source checkout (default branch in this repository is "main").
# Lab mirror for GitHub; harmless when the runner already rewrites GitHub URLs.
if ! git config --global --get-regexp 'url\..*insteadOf' >/dev/null 2>&1; then
    git config --global url."https://gh-proxy.test.osinfra.cn/https://github.com/".insteadOf "https://github.com/"
fi
if [[ ! -d "${SRC}/.git" ]]; then
    say "cloning ${REPO_URL} (${REPO_REF})"
    git clone --depth 1 --branch "$REPO_REF" "$REPO_URL" "$SRC" \
        || fail "cannot clone ${REPO_URL}"
fi
BOLT_SHA="$(git -C "$SRC" rev-parse HEAD)"
say "bolt source commit ${BOLT_SHA}"

# 5. Bolt's patched Conan recipe index (provided by the repository itself).
# Upstream install-bolt-deps.sh removes the checkout and clones conan-center-index
# from GitHub on every run. A pre-seeded ${ASSET_DIR}/conan-center-index.git (bare
# clone, or a directory that contains .git) removes that dependency on the network.
# The clone goes through file:// on purpose: a plain local-path clone hardlinks
# objects, so the libiberty patch below would write into the read-only asset tree.
cci_local=""
for candidate in "${ASSET_DIR}/conan-center-index.git" "${ASSET_DIR}/conan-center-index"; do
    if [[ -e "$candidate" ]] && git -C "$candidate" rev-parse --git-dir >/dev/null 2>&1; then
        cci_local="$candidate"
        break
    fi
done
say "installing the Bolt Conan recipe index"
if [[ -n "$cci_local" ]]; then
    cci_ref="$(git -C "$SRC" describe --exact-match --tags HEAD 2>/dev/null || true)"
    cci_ref="${cci_ref:-main}"
    if git -C "$cci_local" rev-parse --verify --quiet "refs/heads/${cci_ref}" >/dev/null \
            || git -C "$cci_local" rev-parse --verify --quiet "refs/tags/${cci_ref}" >/dev/null; then
        say "using pre-downloaded conan-center-index (${cci_ref}) from ${cci_local}"
        printf '[deps] using pre-downloaded conan-center-index (%s) from %s\n' "$cci_ref" "$cci_local"
        "${SRC}/scripts/install-bolt-deps.sh" --branch "$cci_ref" \
            --repository "file://${cci_local}" \
            || fail "cannot configure the Bolt Conan recipe index"
    else
        say "pre-downloaded ${cci_local} has no ${cci_ref} ref; cloning from upstream"
        "${SRC}/scripts/install-bolt-deps.sh" || fail "cannot configure the Bolt Conan recipe index"
    fi
else
    "${SRC}/scripts/install-bolt-deps.sh" || fail "cannot configure the Bolt Conan recipe index"
fi

# libiberty comes from the GCC tarball and relies on headers that GCC includes
# implicitly; Clang 22 rejects those sources without the explicit includes.
python3 - "${CONAN_HOME}/conan-center-index/recipes/libiberty/all/conanfile.py" <<'PY' || say "libiberty patch not applied"
import sys
from pathlib import Path
path = Path(sys.argv[1])
if not path.is_file():
    raise SystemExit(0)
text = path.read_text()
if "BOLT_HEADER_FIX" in text:
    raise SystemExit(0)
anchor = "        tc = AutotoolsToolchain(self)\n"
addition = (
    "        tc = AutotoolsToolchain(self)\n"
    "        # BOLT_HEADER_FIX: headers GCC includes implicitly.\n"
    "        tc.extra_cflags.extend([\"-include\", \"limits.h\", \"-include\", \"fcntl.h\", \"-include\", \"unistd.h\"])\n"
)
if anchor not in text:
    raise SystemExit(1)
path.write_text(text.replace(anchor, addition, 1))
PY

# 6. Conan profiles. Prefer the repository's own configurator; fall back to a
# minimal Clang 22 profile when it cannot run in this container.
conan profile detect --force >/dev/null
if ! python3 "${SRC}/scripts/configure-conan-profile.py" --compiler clang-22; then
    say "automatic profile configuration failed; writing a minimal Clang 22 profile"
    write_profile() {
        cat > "$1" <<PROFILE
[settings]
arch=${CONAN_ARCH}
build_type=Release
compiler=clang
compiler.cppstd=gnu23
compiler.libcxx=libc++
compiler.version=22
os=Linux
[conf]
tools.build:compiler_executables={"c": "${LLVM_PREFIX}/bin/clang", "cpp": "${LLVM_PREFIX}/bin/clang++"}
PROFILE
    }
    write_profile "${CONAN_HOME}/profiles/host-profile"
    write_profile "${CONAN_HOME}/profiles/build-profile"
fi
conan profile show -pr:h host-profile > "${RESULTS}/bolt-source-conan-profile.log" 2>&1 || true

# Tool requirements (cmake, ninja, autoconf, m4, ...) are plain C/C++ programs.
# Build them with the distribution GCC; Clang 22 is only needed for Bolt itself.
cat > "${CONAN_HOME}/profiles/build-profile" <<PROFILE
[settings]
arch=${CONAN_ARCH}
build_type=Release
compiler=gcc
compiler.cppstd=gnu17
compiler.libcxx=libstdc++11
compiler.version=12
os=Linux
[conf]
tools.build:compiler_executables={"c": "/usr/bin/gcc", "cpp": "/usr/bin/g++"}
PROFILE

# openEuler keeps the GCC runtime objects (crtbeginS.o, libgcc_s, libstdc++) outside
# Clang's default search path, and old C sources (libiberty) rely on headers that
# GCC includes implicitly. Point the driver at the GCC installation and add the
# headers explicitly.
GCC_LIBDIR="$(dirname "$(gcc -print-file-name=libgcc_s.so 2>/dev/null)")"
if [[ -d "$GCC_LIBDIR" && -f "${GCC_LIBDIR}/crtbeginS.o" ]]; then
    export LIBRARY_PATH="${GCC_LIBDIR}${LIBRARY_PATH:+:${LIBRARY_PATH}}"
    export CCC_OVERRIDE_OPTIONS="+--gcc-install-dir=${GCC_LIBDIR}"
    for profile in host-profile build-profile; do
        file="${CONAN_HOME}/profiles/${profile}"
        [[ -f "$file" ]] || continue
        # Pin the baseline ISA on aarch64: on SVE-capable hosts Bolt's mixed
        # NEON/SVE batch code fails to compile, while the NEON path is what
        # upstream CI covers. x86_64 keeps the toolchain's default ISA.
        if [[ "$TARGET_ARCH" == "aarch64" ]]; then
            sed -i "s|^tools\.build:cxxflags=.*|tools.build:cxxflags=['--gcc-install-dir=${GCC_LIBDIR}','-march=armv8-a']|" "$file"
            sed -i "s|^tools\.build:cflags=.*|tools.build:cflags=['-march=armv8-a']|" "$file"
        else
            sed -i "s|^tools\.build:cxxflags=.*|tools.build:cxxflags=['--gcc-install-dir=${GCC_LIBDIR}']|" "$file"
            sed -i "s|^tools\.build:cflags=.*|tools.build:cflags=[]|" "$file"
        fi
    done
    say "gcc runtime libraries: ${GCC_LIBDIR}"
fi

# 7. Build. JIT is disabled to keep the build bounded; Spark compatibility is on.
say "prewarming Conan sources from the fastest mirror"
prewarm_args=("$SRC" "$CONAN_HOME")
[[ -d "${ASSET_DIR}/conan-sources" ]] && prewarm_args+=("${ASSET_DIR}/conan-sources")
python3 "${ADAPTER}/scripts/prewarm_sources.py" "${prewarm_args[@]}" || say "source prewarm failed; conan will download sources itself"
# A stale in-flight marker makes Conan discard a complete source backup.
rm -f "${CONAN_HOME}"/source-backup/s/*.dirty

say "building Bolt for ${TARGET_ARCH} (release, spark compatible, no JIT)"
started="$(date -u '+%Y-%m-%dT%H:%M:%SZ')"
cd "$SRC"
NUM_THREADS="$(nproc)" make conan_build BUILD_TYPE=Release \
    CONAN_OPTIONS="-o bolt/*:spark_compatible=True -o bolt/*:enable_jit=False -o bolt/*:enable_paimon=False" \
    || fail "bolt build failed"
finished="$(date -u '+%Y-%m-%dT%H:%M:%SZ')"

# 8. Prove the build produced the native artifacts and record the evidence.
mapfile -t artifacts < <(find "${SRC}/_build/Release" -maxdepth 3 \
    \( -name 'libbolt*.so*' -o -name 'libbolt*.a' -o -name 'bolt_engine' \) -type f | sort)
[[ ${#artifacts[@]} -gt 0 ]] || fail "bolt build produced no native artifacts"

python3 - "$RESULTS" "$REPO_URL" "$REPO_REF" "$BOLT_SHA" "$started" "$finished" \
    "$(clang --version | head -1)" "$(conan --version)" "${artifacts[@]}" <<'PY'
import json, sys
from pathlib import Path

results, repo, ref, sha, started, finished, clang, conan, *artifacts = sys.argv[1:]
Path(results, "bolt-source-build.json").write_text(json.dumps({
    "repository": repo,
    "ref": ref,
    "commit": sha,
    "clang": clang,
    "conan": conan,
    "started": started,
    "finished": finished,
    "spark_compatible": True,
    "enable_jit": False,
    "artifacts": [Path(a).name for a in artifacts],
    "artifact_paths": artifacts,
}, indent=2) + "\n")
PY
say "compiled $(printf '%s ' "${artifacts[@]##*/}")"
