#!/usr/bin/env bash
# Build the BoostKit jemalloc fork inside the private task container.
#
# The fork is required for --with-lg-ngroup=1; stock jemalloc 5.4.0 silently
# ignores that option, so every successful build is checked for the option and
# for SC_LG_NGROUP == 1 before build_variant.json is written.
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

JEMALLOC_BUILD_LOG_NAME=jemalloc-build.log
JEMALLOC_CONFIGURE_LOG_NAME=jemalloc-configure.log
JEMALLOC_NGROUP_LOG_NAME=jemalloc-ngroup-macros.txt
JEMALLOC_PRELOAD_LOG_NAME=jemalloc-preload-check.txt
JEMALLOC_RUNTIME_LOG_NAME=jemalloc-runtime-check.txt
JEMALLOC_RUNTIME_ENV_NAME=jemalloc-runtime.env

JEMALLOC_SOURCE_KIND=""
JEMALLOC_SOURCE_PATH=""
JEMALLOC_CLEANUP_RUN_ID=""

usage() {
    printf 'Usage: %s [--architecture x86_64|aarch64] [--run-id ID] [--work-dir ABSOLUTE_PATH]\n' "$0"
}

jemalloc_tail_log() {
    local log="$1" lines="${2:-60}"
    [[ -s "${log}" ]] || return 0
    jemalloc_log "last ${lines} lines of ${log}:" >&2
    tail -n "${lines}" "${log}" >&2
}

# Remove a path only when it is strictly below this task's private work dir.
jemalloc_remove_tree() {
    local path="$1" root="${PERF_WORK_DIR%/}"
    [[ -n "${root}" && "${path}" == "${root}"/* && "${path}" != "${root}" && "${path}" != *'/../'* ]] || {
        jemalloc_log "ERROR: refusing to remove path outside the private work directory: ${path}" >&2
        return 10
    }
    rm -rf -- "${path}"
}

jemalloc_sha256_file() {
    local path="$1"
    if command -v sha256sum >/dev/null 2>&1; then
        sha256sum "${path}" | awk '{print $1}'
    elif command -v shasum >/dev/null 2>&1; then
        shasum -a 256 "${path}" | awk '{print $1}'
    else
        python3 - "${path}" <<'PY'
import hashlib
import sys

digest = hashlib.sha256()
with open(sys.argv[1], "rb") as handle:
    for chunk in iter(lambda: handle.read(1024 * 1024), b""):
        digest.update(chunk)
print(digest.hexdigest())
PY
    fi
}

# Print "<sha256> <file-count>" for a source tree.
jemalloc_source_manifest() {
    python3 - "$1" <<'PY'
import hashlib
import sys
from pathlib import Path

root = Path(sys.argv[1])
records = []
for path in sorted(root.rglob("*")):
    if path.is_symlink() or not path.is_file():
        continue
    if ".git" in path.relative_to(root).parts or "autom4te.cache" in path.relative_to(root).parts:
        continue
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    records.append(f"{digest.hexdigest()} {path.relative_to(root).as_posix()}")
manifest = hashlib.sha256("\n".join(records).encode("utf-8")).hexdigest()
print(f"{manifest} {len(records)}")
PY
}

# The GitCode source download used to carry the commit in the ZIP comment.
# It is only metadata: the build still verifies the source tree and the
# resulting VERSION/configure summary.
jemalloc_archive_commit() {
    local path="$1"
    case "${path}" in
        *.zip|*.ZIP) ;;
        *) return 0 ;;
    esac
    python3 - "${path}" <<'PY'
import re
import sys
import zipfile

try:
    with zipfile.ZipFile(sys.argv[1]) as archive:
        comment = archive.comment.decode("utf-8", "replace").strip()
except Exception:
    sys.exit(0)
if re.fullmatch(r"[0-9a-fA-F]{40}", comment):
    print(comment.lower())
PY
}

jemalloc_root_exec() {
    local -a proxy=()
    [[ -z "${PERF_PROXY:-}" ]] || proxy=(-e "http_proxy=${PERF_PROXY}" -e "https_proxy=${PERF_PROXY}")
    docker exec --user 0 "${proxy[@]}" "${JEMALLOC_CONTAINER}" "$@"
}

jemalloc_select_source() {
    local dir="${JEMALLOC_OFFLINE_DIR}" archive
    local -a archives=()

    JEMALLOC_SOURCE_KIND=""
    JEMALLOC_SOURCE_PATH=""

    if [[ -n "${JEMALLOC_SOURCE_ARCHIVE}" ]]; then
        JEMALLOC_SOURCE_PATH="${JEMALLOC_SOURCE_ARCHIVE}"
        [[ "${JEMALLOC_SOURCE_PATH}" == /* ]] || JEMALLOC_SOURCE_PATH="$(cd "$(dirname "${JEMALLOC_SOURCE_PATH}")" 2>/dev/null && pwd)/$(basename "${JEMALLOC_SOURCE_PATH}")"
        [[ -f "${JEMALLOC_SOURCE_PATH}" && -r "${JEMALLOC_SOURCE_PATH}" ]] || {
            jemalloc_log "ERROR: JEMALLOC_SOURCE_ARCHIVE is not a readable file: ${JEMALLOC_SOURCE_ARCHIVE}" >&2
            return 30
        }
        JEMALLOC_SOURCE_KIND=archive
        return 0
    fi

    if [[ -d "${JEMALLOC_OFFLINE_SOURCE_DIR}" ]] &&
        { [[ -f "${JEMALLOC_OFFLINE_SOURCE_DIR}/configure" ]] || [[ -f "${JEMALLOC_OFFLINE_SOURCE_DIR}/configure.ac" ]]; }; then
        JEMALLOC_SOURCE_KIND=directory
        JEMALLOC_SOURCE_PATH="${JEMALLOC_OFFLINE_SOURCE_DIR}"
        return 0
    fi

    if [[ -d "${dir}" ]]; then
        shopt -s nullglob
        archives=("${dir}"/jemalloc*boostkit*.tar.xz "${dir}"/jemalloc*boostkit*.tar.gz \
            "${dir}"/jemalloc*boostkit*.tar.bz2 "${dir}"/jemalloc*boostkit*.tgz)
        shopt -u nullglob
    fi
    if ((${#archives[@]} > 1)); then
        jemalloc_log "ERROR: multiple BoostKit jemalloc archives found under ${dir}; set JEMALLOC_SOURCE_ARCHIVE explicitly:" >&2
        printf '  %s\n' "${archives[@]}" >&2
        return 30
    fi
    if ((${#archives[@]} == 1)); then
        archive="${archives[0]}"
        [[ -r "${archive}" ]] || { jemalloc_log "ERROR: archive is not readable: ${archive}" >&2; return 30; }
        JEMALLOC_SOURCE_KIND=archive
        JEMALLOC_SOURCE_PATH="${archive}"
        return 0
    fi

    JEMALLOC_SOURCE_KIND=git
    JEMALLOC_SOURCE_PATH="${PERF_WORK_DIR%/}/jemalloc-src"
    return 0
}

jemalloc_install_dependencies() {
    local log="$1"
    shift
    local -a packages=("$@") dnf_options=()
    local tool
    [[ -z "${PERF_PROXY:-}" ]] || dnf_options+=("--setopt=proxy=${PERF_PROXY}")
    jemalloc_log "installing optimized-build dependencies in the private container: ${packages[*]}"
    if ! jemalloc_root_exec dnf "${dnf_options[@]}" install -y \
        --setopt=install_weak_deps=False --setopt=tsflags=noscripts "${packages[@]}" >> "${log}" 2>&1; then
        jemalloc_log 'ERROR: failed to install optimized-build dependencies' >&2
        jemalloc_tail_log "${log}"
        return 30
    fi
    # tsflags=noscripts skips the package scriptlets, so refresh the loader cache
    # explicitly; this is the same workaround used by other openEuler cases.
    jemalloc_root_exec ldconfig >> "${log}" 2>&1 || true
    for tool in gcc make tar; do
        jemalloc_container_exec bash -c 'command -v "$1" >/dev/null' _ "${tool}" || {
            jemalloc_log "ERROR: required build tool is missing after dnf: ${tool}" >&2
            return 30
        }
    done
}

jemalloc_clone_repository() {
    local repo="$1" ref="$2" dest="$3" log="$4" actual
    [[ -n "${repo}" && -n "${ref}" ]] || { jemalloc_log 'ERROR: repository and ref must not be empty' >&2; return 30; }
    [[ ! -e "${dest}" ]] || { jemalloc_log "ERROR: source directory already exists: ${dest}" >&2; return 20; }

    if [[ -n "${JEMALLOC_COMMIT}" ]]; then
        jemalloc_log "cloning ${repo} and checking out commit ${JEMALLOC_COMMIT} inside the container"
        if ! jemalloc_container_exec env GIT_TERMINAL_PROMPT=0 git clone "${repo}" "${dest}" >> "${log}" 2>&1; then
            jemalloc_remove_tree "${dest}" || true
            jemalloc_log 'ERROR: git clone failed; verify Runner network access to the repository' >&2
            jemalloc_tail_log "${log}"
            return 30
        fi
        if ! jemalloc_container_exec git -C "${dest}" checkout "${JEMALLOC_COMMIT}" >> "${log}" 2>&1; then
            jemalloc_remove_tree "${dest}" || true
            jemalloc_log "ERROR: commit ${JEMALLOC_COMMIT} is not available in ${repo}" >&2
            jemalloc_tail_log "${log}"
            return 30
        fi
    else
        jemalloc_log "cloning ${repo} (ref ${ref}) inside the container"
        if ! jemalloc_container_exec env GIT_TERMINAL_PROMPT=0 \
            git clone --depth 1 --branch "${ref}" "${repo}" "${dest}" >> "${log}" 2>&1; then
            jemalloc_remove_tree "${dest}" || true
            jemalloc_log "shallow clone of ref ${ref} failed; retrying a full clone"
            if ! jemalloc_container_exec env GIT_TERMINAL_PROMPT=0 git clone "${repo}" "${dest}" >> "${log}" 2>&1; then
                jemalloc_remove_tree "${dest}" || true
                jemalloc_log 'ERROR: git clone failed; verify Runner network access to the repository' >&2
                jemalloc_tail_log "${log}"
                return 30
            fi
            if ! jemalloc_container_exec git -C "${dest}" checkout "${ref}" >> "${log}" 2>&1; then
                jemalloc_remove_tree "${dest}" || true
                jemalloc_log "ERROR: ref ${ref} is not available in ${repo}; set JEMALLOC_REF to the fork branch" >&2
                jemalloc_tail_log "${log}"
                return 30
            fi
        fi
    fi

    actual="$(jemalloc_container_exec git -C "${dest}" rev-parse HEAD 2>>"${log}")" || {
        jemalloc_log 'ERROR: cannot read the cloned commit' >&2
        return 30
    }
    actual="$(printf '%s' "${actual}" | tr -d '\r\n')"
    if [[ -n "${JEMALLOC_COMMIT}" ]] &&
        [[ "${actual}" != "${JEMALLOC_COMMIT}"* && "${JEMALLOC_COMMIT}" != "${actual}"* ]]; then
        jemalloc_log "ERROR: cloned commit ${actual} does not match JEMALLOC_COMMIT=${JEMALLOC_COMMIT}" >&2
        return 30
    fi
}

jemalloc_prepare_source() {
    local kind="$1" path="$2" src="$3" work="$4" log="$5"
    local archive stage

    case "${kind}" in
        directory)
            [[ ! -e "${src}" ]] || { jemalloc_log "ERROR: source directory already exists: ${src}" >&2; return 20; }
            jemalloc_log "copying offline BoostKit jemalloc source tree ${path}"
            cp -a -- "${path}" "${src}" || {
                jemalloc_log "ERROR: failed to copy source tree ${path}" >&2
                return 30
            }
            ;;
        archive)
            archive="${path}"
            if [[ "${archive}" != "${work%/}"/* ]]; then
                mkdir -p "${work}/jemalloc-source" || return 30
                cp -- "${archive}" "${work}/jemalloc-source/$(basename "${archive}")" || {
                    jemalloc_log "ERROR: failed to copy source archive into the private work directory" >&2
                    return 30
                }
                archive="${work}/jemalloc-source/$(basename "${archive}")"
            fi
            [[ -s "${archive}" ]] || { jemalloc_log "ERROR: source archive is empty: ${archive}" >&2; return 30; }
            jemalloc_log "extracting BoostKit jemalloc source archive ${archive}"
            stage="${work}/jemalloc-extract"
            [[ ! -e "${stage}" ]] || jemalloc_remove_tree "${stage}" || return $?
            jemalloc_container_exec mkdir -p "${stage}" || return 30
            case "${archive}" in
                *.zip|*.ZIP)
                if ! jemalloc_container_exec unzip -q "${archive}" -d "${stage}" >> "${log}" 2>&1; then
                    jemalloc_log 'ERROR: failed to extract the jemalloc source zip archive' >&2
                    jemalloc_tail_log "${log}"
                    return 30
                fi
                ;;
                *)
                    if ! jemalloc_container_exec tar -xf "${archive}" -C "${stage}" >> "${log}" 2>&1; then
                        jemalloc_log 'ERROR: failed to extract the jemalloc source archive' >&2
                        jemalloc_tail_log "${log}"
                        return 30
                    fi
                    ;;
            esac
            if ! jemalloc_container_exec bash -c '
                set -e
                stage="$1"
                dest="$2"
                shopt -s nullglob dotglob
                entries=("$stage"/*)
                if ((${#entries[@]} == 1)) && [[ -d "${entries[0]}" ]]; then
                    mv -- "${entries[0]}" "$dest"
                else
                    mv -- "$stage" "$dest"
                fi
            ' _ "${stage}" "${src}" >> "${log}" 2>&1; then
                jemalloc_log 'ERROR: failed to move the extracted source into the private work directory' >&2
                jemalloc_tail_log "${log}"
                return 30
            fi
            ;;
        git)
            jemalloc_clone_repository "${JEMALLOC_REPOSITORY}" "${JEMALLOC_REF}" "${src}" "${log}" || return $?
            ;;
        *)
            jemalloc_log "ERROR: unsupported source kind: ${kind}" >&2
            return 30
            ;;
    esac
}

# The upstream dev tree keeps VERSION in .gitignore, so a source ZIP has no
# VERSION file.  Seed it from the requested case version and the ZIP's commit
# metadata before autogen/configure, otherwise jemalloc creates 0.0.0-... and
# the Framework version check fails.
jemalloc_seed_source_version() {
    local src="$1" gid
    [[ ! -e "${src}/VERSION" ]] || return 0
    gid="${JEMALLOC_SOURCE_COMMIT:-}"
    [[ "${gid}" =~ ^[0-9a-fA-F]{7,40}$ ]] || gid="0000000000000000000000000000000000000000"
    printf '%s-0-g%s\n' "${SOFTWARE_VERSION:-5.4.0}" "${gid}" > "${src}/VERSION" || return 30
    JEMALLOC_VERSION_SEEDED=true
    jemalloc_log "seeded ${src}/VERSION with ${SOFTWARE_VERSION:-5.4.0}-0-g${gid} (dev source has no VERSION file)"
}

jemalloc_prepare_configure() {
    local src="$1" log="$2"
    if [[ ! -f "${src}/configure" ]]; then
        [[ -f "${src}/autogen.sh" ]] || {
            jemalloc_log "ERROR: source has neither configure nor autogen.sh: ${src}" >&2
            return 30
        }
        jemalloc_log 'no configure script in the source tree; running autogen.sh in the container'
        if ! jemalloc_container_exec bash -c 'cd "$1" && bash ./autogen.sh' _ "${src}" >> "${log}" 2>&1; then
            jemalloc_log 'ERROR: autogen.sh failed' >&2
            jemalloc_tail_log "${log}"
            return 40
        fi
    fi
    [[ -f "${src}/configure" ]] || { jemalloc_log "ERROR: configure is missing after autogen: ${src}" >&2; return 40; }
}

jemalloc_configure_and_make() {
    local src="$1" install="$2" configure_log="$3" build_log="$4"
    : > "${configure_log}"
    jemalloc_log "configuring with: ${JEMALLOC_CONFIGURE_OPTIONS[*]}"
    if ! jemalloc_container_exec env JEMALLOC_SRC_DIR="${src}" JEMALLOC_PREFIX="${install}" bash -c '
        cd "$JEMALLOC_SRC_DIR" || exit 1
        exec bash ./configure --prefix="$JEMALLOC_PREFIX" "$@"
    ' _ "${JEMALLOC_CONFIGURE_OPTIONS[@]}" > "${configure_log}" 2>&1; then
        jemalloc_log 'ERROR: jemalloc configure failed' >&2
        jemalloc_tail_log "${configure_log}"
        return 40
    fi
    # autoconf only warns about an unknown --with-* option.  Rejecting that
    # warning is what keeps a stock 5.4.0 tarball from passing silently.
    if grep -Eiq 'unrecognized option|unrecognized options' "${configure_log}"; then
        jemalloc_log 'ERROR: configure did not recognize the BoostKit tuning options; refusing to continue with a non-BoostKit source tree' >&2
        grep -Ei 'unrecognized option|unrecognized options' "${configure_log}" >&2 || true
        return 40
    fi
    if ! jemalloc_container_exec env JEMALLOC_SRC_DIR="${src}" bash -c '
        cd "$JEMALLOC_SRC_DIR" && make -j"$(nproc)"
    ' >> "${build_log}" 2>&1; then
        jemalloc_log 'ERROR: jemalloc make failed' >&2
        jemalloc_tail_log "${build_log}"
        return 40
    fi
    if ! jemalloc_container_exec env JEMALLOC_SRC_DIR="${src}" bash -c '
        cd "$JEMALLOC_SRC_DIR" && make install
    ' >> "${build_log}" 2>&1; then
        jemalloc_log 'ERROR: jemalloc make install failed' >&2
        jemalloc_tail_log "${build_log}"
        return 40
    fi
}

jemalloc_verify_build() {
    local src="$1" install="$2" results_dir="$3" log="$4"
    local version_raw version config_raw config_summary lib candidate cppflags
    local compiler_version macros ngroup runtime_log libdir

    if ! version_raw="$(jemalloc_container_exec "${install}/bin/jemalloc-config" --version 2>>"${log}")"; then
        jemalloc_log 'ERROR: built jemalloc-config cannot report its version' >&2
        return 40
    fi
    version="$(printf '%s' "${version_raw}" | tr -d '\r' | sed -n '1p')"
    version="${version%%-*}"
    [[ "${version}" == "${JEMALLOC_VERSION}" ]] || {
        jemalloc_log "ERROR: built version is ${version}, expected ${JEMALLOC_VERSION}" >&2
        return 40
    }

    if ! config_raw="$(jemalloc_container_exec "${install}/bin/jemalloc-config" --config 2>>"${log}")"; then
        jemalloc_log 'ERROR: built jemalloc-config cannot report configure options' >&2
        return 40
    fi
    config_summary="$(printf '%s' "${config_raw}" | tr '\r\n' '  ')"
    [[ "${config_summary}" == *--disable-stats* ]] || {
        jemalloc_log "ERROR: --disable-stats is missing from the built configure options: ${config_summary}" >&2
        return 40
    }
    if [[ "${config_summary}" != *--with-lg-ngroup=1* && "${config_summary}" != *"--with-lg-ngroup 1"* ]]; then
        jemalloc_log "ERROR: --with-lg-ngroup=1 is missing from the built configure options: ${config_summary}" >&2
        return 40
    fi

    lib=""
    for candidate in "${install}/lib/libjemalloc.so.2" "${install}/lib64/libjemalloc.so.2"; do
        if jemalloc_container_exec test -s "${candidate}"; then
            lib="${candidate}"
            break
        fi
    done
    [[ -n "${lib}" ]] || { jemalloc_log "ERROR: no libjemalloc.so.2 under ${install}/lib or lib64" >&2; return 40; }

    if ! compiler_version="$(jemalloc_container_exec gcc --version 2>>"${log}" | sed -n '1p' | tr -d '\r')"; then
        jemalloc_log 'ERROR: cannot read the container compiler version' >&2
        return 40
    fi
    [[ -n "${compiler_version}" ]] || { jemalloc_log 'ERROR: compiler version is empty' >&2; return 40; }

    macros="${results_dir}/${JEMALLOC_NGROUP_LOG_NAME}"
    if ! jemalloc_container_exec env JEMALLOC_SRC_DIR="${src}" JEMALLOC_PREFIX="${install}" bash -c '
        cppflags=$("$JEMALLOC_PREFIX/bin/jemalloc-config" --cppflags)
        exec gcc -E -dM -x c $cppflags -I"$JEMALLOC_SRC_DIR/include" -include jemalloc/internal/sc.h /dev/null
    ' > "${macros}" 2>>"${log}"; then
        jemalloc_log 'ERROR: cannot preprocess jemalloc/internal/sc.h to read SC_LG_NGROUP' >&2
        jemalloc_tail_log "${log}"
        return 40
    fi
    if ! ngroup="$(python3 - "${macros}" <<'PY'
import sys

definitions = {}
with open(sys.argv[1], encoding="utf-8", errors="replace") as handle:
    for line in handle:
        if not line.startswith("#define "):
            continue
        parts = line[8:].strip().split(None, 1)
        definitions[parts[0]] = parts[1].strip() if len(parts) > 1 else ""

def resolve(name):
    seen = set()
    value = ""
    for _ in range(16):
        if name not in definitions or name in seen:
            break
        seen.add(name)
        value = definitions[name].strip()
        while value.startswith("(") and value.endswith(")"):
            value = value[1:-1].strip()
        if value in definitions:
            name = value
            continue
        return value
    return ""

value = resolve("SC_LG_NGROUP") or resolve("LG_NGROUP")
value = value.rstrip("uUlL").strip()
try:
    print(int(value, 0))
except ValueError:
    print(f"unresolved SC_LG_NGROUP={value!r}", file=sys.stderr)
    raise SystemExit(2)
PY
)"; then
        jemalloc_log 'ERROR: libjemalloc was not compiled with LG_NGROUP=1' >&2
        return 40
    fi
    [[ "${ngroup}" == 1 ]] || {
        jemalloc_log "ERROR: SC_LG_NGROUP is ${ngroup}, expected 1; the tuning option did not take effect" >&2
        return 40
    }

    if ! {
        printf 'LD_PRELOAD=%s\nMALLOC_CONF=%s\n' "${lib}" "${JEMALLOC_MALLOC_CONF}"
        jemalloc_container_exec env "LD_PRELOAD=${lib}" "MALLOC_CONF=${JEMALLOC_MALLOC_CONF}" \
            bash -c 'grep -F "$LD_PRELOAD" "/proc/$$/maps"'
    } > "${results_dir}/${JEMALLOC_PRELOAD_LOG_NAME}" 2>&1; then
        jemalloc_log 'ERROR: the private libjemalloc is not mapped through LD_PRELOAD' >&2
        jemalloc_tail_log "${results_dir}/${JEMALLOC_PRELOAD_LOG_NAME}"
        return 40
    fi

    libdir="$(dirname "${lib}")"
    mkdir -p "${PERF_WORK_DIR%/}/jemalloc-tools" || return 30
    cat > "${PERF_WORK_DIR%/}/jemalloc-tools/jemalloc_runtime_check.c" <<'EOF'
#include <stdbool.h>
#include <stddef.h>
#include <stdio.h>

#include <jemalloc/jemalloc.h>

int main(void) {
    size_t threshold = (size_t)-1;
    size_t threshold_size = sizeof(threshold);
    if (mallctl("opt.oversize_threshold", &threshold, &threshold_size, NULL, 0) != 0) {
        perror("mallctl opt.oversize_threshold");
        return 2;
    }

    bool abort_conf = false;
    size_t abort_size = sizeof(abort_conf);
    if (mallctl("opt.abort_conf", &abort_conf, &abort_size, NULL, 0) != 0) {
        perror("mallctl opt.abort_conf");
        return 3;
    }

    printf("opt.oversize_threshold=%zu\n", threshold);
    printf("opt.abort_conf=%d\n", abort_conf ? 1 : 0);
    return (threshold == 0 && abort_conf) ? 0 : 4;
}
EOF
    if ! jemalloc_container_exec env JEMALLOC_PREFIX="${install}" JEMALLOC_TOOLS="${PERF_WORK_DIR%/}/jemalloc-tools" JEMALLOC_LIBDIR="${libdir}" bash -c '
        libs=$("$JEMALLOC_PREFIX/bin/jemalloc-config" --libs)
        gcc -O2 -I"$JEMALLOC_PREFIX/include" "$JEMALLOC_TOOLS/jemalloc_runtime_check.c" \
            -L"$JEMALLOC_LIBDIR" -Wl,-rpath,"$JEMALLOC_LIBDIR" -ljemalloc \
            $libs -o "$JEMALLOC_TOOLS/jemalloc_runtime_check"
    ' >> "${log}" 2>&1; then
        jemalloc_log 'ERROR: failed to compile the mallctl runtime probe' >&2
        jemalloc_tail_log "${log}"
        return 40
    fi
    runtime_log="${results_dir}/${JEMALLOC_RUNTIME_LOG_NAME}"
    if ! jemalloc_container_exec env "LD_PRELOAD=${lib}" "MALLOC_CONF=${JEMALLOC_MALLOC_CONF}" \
        "${PERF_WORK_DIR%/}/jemalloc-tools/jemalloc_runtime_check" > "${runtime_log}" 2>&1; then
        jemalloc_log 'ERROR: mallctl runtime probe failed with the tuned MALLOC_CONF' >&2
        jemalloc_tail_log "${runtime_log}"
        return 40
    fi
    grep -qx 'opt.oversize_threshold=0' "${runtime_log}" || {
        jemalloc_log 'ERROR: runtime opt.oversize_threshold is not 0' >&2
        jemalloc_tail_log "${runtime_log}"
        return 40
    }
    grep -qx 'opt.abort_conf=1' "${runtime_log}" || {
        jemalloc_log 'ERROR: runtime opt.abort_conf is not enabled' >&2
        jemalloc_tail_log "${runtime_log}"
        return 40
    }

    JEMALLOC_BUILT_VERSION="${version}"
    JEMALLOC_BUILT_LIB="${lib}"
    JEMALLOC_CONFIGURE_SUMMARY="${config_summary}"
    JEMALLOC_COMPILER_VERSION="${compiler_version}"
    JEMALLOC_NGROUP="${ngroup}"
    return 0
}

jemalloc_source_identity() {
    local src="$1"
    JEMALLOC_SOURCE_COMMIT=""
    JEMALLOC_SOURCE_TREE=""
    JEMALLOC_SOURCE_BRANCH=""
    if [[ -d "${src}/.git" ]] && command -v git >/dev/null 2>&1; then
        JEMALLOC_SOURCE_COMMIT="$(git -C "${src}" rev-parse HEAD 2>/dev/null || true)"
        JEMALLOC_SOURCE_TREE="$(git -C "${src}" rev-parse 'HEAD^{tree}' 2>/dev/null || true)"
        JEMALLOC_SOURCE_BRANCH="$(git -C "${src}" rev-parse --abbrev-ref HEAD 2>/dev/null || true)"
    fi
    if [[ -n "${JEMALLOC_COMMIT}" ]]; then
        [[ -n "${JEMALLOC_SOURCE_COMMIT}" ]] || {
            jemalloc_log 'ERROR: JEMALLOC_COMMIT is set but the source tree has no git metadata' >&2
            return 30
        }
        [[ "${JEMALLOC_SOURCE_COMMIT}" == "${JEMALLOC_COMMIT}"* || "${JEMALLOC_COMMIT}" == "${JEMALLOC_SOURCE_COMMIT}"* ]] || {
            jemalloc_log "ERROR: source commit ${JEMALLOC_SOURCE_COMMIT} does not match JEMALLOC_COMMIT=${JEMALLOC_COMMIT}" >&2
            return 30
        }
    fi
}

jemalloc_write_runtime_env() {
    local marker="$1" lib="$2" probe="$3"
    {
        printf 'JEMALLOC_VARIANT=optimized\n'
        printf 'JEMALLOC_LIB=%s\n' "${lib}"
        printf 'JEMALLOC_MALLOC_CONF=%s\n' "${JEMALLOC_MALLOC_CONF}"
        printf 'JEMALLOC_RUNTIME_CHECK=%s\n' "${probe}"
    } > "${marker}" || {
        jemalloc_log "ERROR: failed to write runtime marker ${marker}" >&2
        return 30
    }
    chmod 0644 "${marker}" || return 30
}

jemalloc_write_build_variant() {
    local out="$1"
    local version="$2" arch="$3" run_id="$4" install="$5" lib="$6"
    local kind="$7" repository="$8" ref="$9" archive_sha="${10}" manifest_sha="${11}"
    local manifest_files="${12}" offline_path="${13}" options_text="${14}"
    local lib_sha
    lib_sha="$(jemalloc_sha256_file "${lib}")" || return 30
    JEMALLOC_VARIANT=optimized \
    JEMALLOC_SW_VERSION="${version}" \
    JEMALLOC_ARCH="${arch}" \
    JEMALLOC_RUN_ID="${run_id}" \
    JEMALLOC_IMAGE_NAME="${JEMALLOC_IMAGE}" \
    JEMALLOC_COMPILER="${JEMALLOC_COMPILER_VERSION}" \
    JEMALLOC_CONFIGURE_OPTIONS_TEXT="${options_text}" \
    JEMALLOC_CONFIGURE_SUMMARY="${JEMALLOC_CONFIGURE_SUMMARY}" \
    JEMALLOC_INSTALL_DIR="${install}" \
    JEMALLOC_LIBRARY="${lib}" \
    JEMALLOC_LIBRARY_SHA="${lib_sha}" \
    JEMALLOC_MALLOC_CONF_VALUE="${JEMALLOC_MALLOC_CONF}" \
    JEMALLOC_SOURCE_KIND="${kind}" \
    JEMALLOC_SOURCE_REPOSITORY="${repository}" \
    JEMALLOC_SOURCE_REF="${ref}" \
    JEMALLOC_SOURCE_COMMIT="${JEMALLOC_SOURCE_COMMIT}" \
    JEMALLOC_SOURCE_TREE="${JEMALLOC_SOURCE_TREE}" \
    JEMALLOC_SOURCE_BRANCH="${JEMALLOC_SOURCE_BRANCH}" \
    JEMALLOC_ARCHIVE_SHA="${archive_sha}" \
    JEMALLOC_MANIFEST_SHA="${manifest_sha}" \
    JEMALLOC_MANIFEST_FILES="${manifest_files}" \
    JEMALLOC_OFFLINE_PATH="${offline_path}" \
    JEMALLOC_VERSION_SEEDED_VALUE="${JEMALLOC_VERSION_SEEDED}" \
    JEMALLOC_NGROUP_VALUE="${JEMALLOC_NGROUP}" \
    python3 - "${out}" <<'PY' || return 40
import json
import os
import sys

options = [line for line in os.environ["JEMALLOC_CONFIGURE_OPTIONS_TEXT"].splitlines() if line]
payload = {
    "variant": "optimized",
    "software_version": os.environ["JEMALLOC_SW_VERSION"],
    "architecture": os.environ["JEMALLOC_ARCH"],
    "run_id": os.environ["JEMALLOC_RUN_ID"],
    "compiler": {
        "command": "gcc",
        "version": os.environ["JEMALLOC_COMPILER"],
        "image": os.environ["JEMALLOC_IMAGE_NAME"],
    },
    "optimization": {
        "component": "jemalloc",
        "configure_options": options,
        "configure_summary": os.environ["JEMALLOC_CONFIGURE_SUMMARY"],
        "version": os.environ["JEMALLOC_SW_VERSION"],
        "install_dir": os.environ["JEMALLOC_INSTALL_DIR"],
        "library": os.environ["JEMALLOC_LIBRARY"],
        "library_sha256": os.environ["JEMALLOC_LIBRARY_SHA"],
        "runtime_environment": {
            "LD_PRELOAD": os.environ["JEMALLOC_LIBRARY"],
            "MALLOC_CONF": os.environ["JEMALLOC_MALLOC_CONF_VALUE"],
        },
        "source": {
            "kind": os.environ["JEMALLOC_SOURCE_KIND"],
            "repository": os.environ["JEMALLOC_SOURCE_REPOSITORY"],
            "ref": os.environ["JEMALLOC_SOURCE_REF"],
            "commit": os.environ["JEMALLOC_SOURCE_COMMIT"],
            "tree": os.environ["JEMALLOC_SOURCE_TREE"],
            "branch": os.environ["JEMALLOC_SOURCE_BRANCH"],
            "archive_sha256": os.environ["JEMALLOC_ARCHIVE_SHA"],
            "manifest_sha256": os.environ["JEMALLOC_MANIFEST_SHA"],
            "manifest_files": int(os.environ["JEMALLOC_MANIFEST_FILES"]),
            "offline_path": os.environ["JEMALLOC_OFFLINE_PATH"],
            "version_seeded": os.environ["JEMALLOC_VERSION_SEEDED_VALUE"] == "true",
        },
    },
    "verification": {
        "preload": "passed",
        "stats_disabled": True,
        "lg_ngroup": int(os.environ["JEMALLOC_NGROUP_VALUE"]),
        "runtime_check": "passed",
        "preload_log": "jemalloc-preload-check.txt",
        "runtime_check_log": "jemalloc-runtime-check.txt",
        "ngroup_macros": "jemalloc-ngroup-macros.txt",
    },
    "parameters": {"variant": "optimized"},
}
with open(sys.argv[1], "w", encoding="utf-8") as handle:
    json.dump(payload, handle, indent=2, sort_keys=True)
    handle.write("\n")
PY
}

build_jemalloc_optimized() {
    local arch run_id work_dir results_dir
    local src install configure_log build_log
    local -a packages=(gcc make tar bzip2 gzip xz coreutils autoconf automake libtool m4 perl)
    local repository="" ref="" archive_sha="" manifest_sha="" manifest_files="" offline_path=""
    local options_text
    local src_path kind

    JEMALLOC_VERSION_SEEDED=false
    JEMALLOC_SOURCE_COMMIT=""
    JEMALLOC_SOURCE_TREE=""
    JEMALLOC_SOURCE_BRANCH=""

    local arch_value
    arch_value="$(jemalloc_arch "${EXPECTED_ARCH:-$(uname -m)}")" || return 20
    arch="${arch_value}"
    run_id="${PERF_RUN_ID:-local-$(date -u '+%Y%m%dT%H%M%SZ')-$$}"
    work_dir="${PERF_WORK_DIR:-}"

    while (($#)); do
        case "$1" in
            --architecture) arch_value="$(jemalloc_arch "$2")" || return 20; arch="${arch_value}"; shift 2 ;;
            --run-id) run_id="$2"; shift 2 ;;
            --work-dir) work_dir="$2"; shift 2 ;;
            -h|--help) usage; return 0 ;;
            *) usage >&2; return 10 ;;
        esac
    done

    [[ "${arch}" == "$(jemalloc_arch "$(uname -m)")" ]] || { jemalloc_log 'ERROR: requested architecture differs from host' >&2; return 20; }
    [[ "${SOFTWARE_VERSION:-5.4.0}" == "${JEMALLOC_VERSION}" ]] || { jemalloc_log 'ERROR: only jemalloc 5.4.0 is supported' >&2; return 10; }
    [[ "${run_id}" =~ ^[A-Za-z0-9._-]+$ ]] || { jemalloc_log 'ERROR: unsafe run ID' >&2; return 10; }
    work_dir="${work_dir:-/home/runner/boostkit-perf/jemalloc/5.4.0/${arch}/${run_id}}"
    [[ "${work_dir}" == /home/runner/boostkit-perf/jemalloc/5.4.0/${arch}/* && "${work_dir}" != *'/../'* ]] || {
        jemalloc_log 'ERROR: work directory must be under the private jemalloc version/architecture directory' >&2
        return 10
    }
    results_dir="${RESULTS_DIR:-${work_dir}/results}"
    [[ "${results_dir}" == /* ]] || { jemalloc_log 'ERROR: results directory must be absolute' >&2; return 10; }

    command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1 || {
        jemalloc_log 'ERROR: Docker is unavailable' >&2
        return 30
    }
    # The work directory is both the build root and the container bind mount.
    PERF_WORK_DIR="${work_dir}"
    export PERF_WORK_DIR
    mkdir -p "${work_dir}" "${results_dir}" || return 30
    # Never let a stale success marker from an earlier attempt survive a failure.
    rm -f -- "${results_dir}/build_variant.json" "${work_dir}/jemalloc-runtime.env"

    jemalloc_load_image "${arch}" "${work_dir}" || return $?
    jemalloc_start_container "${work_dir}" "${run_id}" || return $?
    JEMALLOC_CLEANUP_RUN_ID="${run_id}"
    trap 'jemalloc_stop_container "${JEMALLOC_CLEANUP_RUN_ID}"' EXIT

    configure_log="${results_dir}/${JEMALLOC_CONFIGURE_LOG_NAME}"
    build_log="${results_dir}/${JEMALLOC_BUILD_LOG_NAME}"
    : > "${build_log}"

    jemalloc_select_source || return $?
    kind="${JEMALLOC_SOURCE_KIND}"
    src_path="${JEMALLOC_SOURCE_PATH}"
    case "${kind}" in
        git) packages+=(git) ;;
    esac
    case "${src_path}" in
        *.zip|*.ZIP) packages+=(unzip) ;;
    esac

    jemalloc_install_dependencies "${build_log}" "${packages[@]}" || return $?

    src="${work_dir}/jemalloc-src"
    install="${work_dir}/jemalloc-install"
    [[ ! -e "${src}" ]] || { jemalloc_log "ERROR: source directory already exists: ${src}" >&2; return 20; }
    [[ ! -e "${install}" ]] || { jemalloc_log "ERROR: install directory already exists: ${install}" >&2; return 20; }

    jemalloc_prepare_source "${kind}" "${src_path}" "${src}" "${work_dir}" "${build_log}" || return $?
    jemalloc_source_identity "${src}" || return $?
    if [[ -z "${JEMALLOC_SOURCE_COMMIT}" ]]; then
        JEMALLOC_SOURCE_COMMIT="$(jemalloc_archive_commit "${src_path}")"
    fi
    jemalloc_seed_source_version "${src}" || return $?

    if [[ "${kind}" == archive ]]; then
        archive_sha="$(jemalloc_sha256_file "${src_path}")" || return 30
        offline_path="${src_path}"
    elif [[ "${kind}" == directory ]]; then
        offline_path="${src_path}"
    fi
    # autogen.sh generates configure and friends, so fingerprint the tree after
    # it and before configure writes its own build artifacts into the source.
    jemalloc_prepare_configure "${src}" "${build_log}" || return $?
    local manifest
    manifest="$(jemalloc_source_manifest "${src}")" || {
        jemalloc_log 'ERROR: failed to compute the source manifest' >&2
        return 30
    }
    manifest_sha="${manifest%% *}"
    manifest_files="${manifest##* }"

    jemalloc_configure_and_make "${src}" "${install}" "${configure_log}" "${build_log}" || return $?
    jemalloc_verify_build "${src}" "${install}" "${results_dir}" "${build_log}" || return $?

    case "${kind}" in
        git) repository="${JEMALLOC_REPOSITORY}"; ref="${JEMALLOC_REF}" ;;
    esac

    jemalloc_write_runtime_env "${work_dir}/jemalloc-runtime.env" "${JEMALLOC_BUILT_LIB}" \
        "${work_dir}/jemalloc-tools/jemalloc_runtime_check" || return $?

    if [[ -n "${PERF_ACTUAL_VERSION_FILE:-}" ]]; then
        mkdir -p "$(dirname "${PERF_ACTUAL_VERSION_FILE}")" || return 30
        printf '%s\n' "${JEMALLOC_BUILT_VERSION}" > "${PERF_ACTUAL_VERSION_FILE}" || return 30
    fi

    options_text="$(printf '%s\n' "${JEMALLOC_CONFIGURE_OPTIONS[@]}")"
    jemalloc_write_build_variant "${results_dir}/build_variant.json" \
        "${JEMALLOC_BUILT_VERSION}" "${arch}" "${run_id}" "${install}" "${JEMALLOC_BUILT_LIB}" \
        "${kind}" "${repository}" "${ref}" "${archive_sha}" "${manifest_sha}" \
        "${manifest_files}" "${offline_path}" "${options_text}" || return $?

    trap - EXIT
    jemalloc_log "verified BoostKit jemalloc ${JEMALLOC_BUILT_VERSION} (LG_NGROUP=1, stats disabled) at ${JEMALLOC_BUILT_LIB}"
    jemalloc_log "runtime MALLOC_CONF=${JEMALLOC_MALLOC_CONF}"
    jemalloc_log "private build and container retained for start/test: ${work_dir}"
    return 0
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    build_jemalloc_optimized "$@"
fi
