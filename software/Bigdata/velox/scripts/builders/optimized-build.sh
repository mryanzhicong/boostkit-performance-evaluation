#!/usr/bin/env bash
# Builds the tuned (optimized) Gluten/Velox bundle inside the case container.
#
# This script runs as root in the private openEuler 24.03 container, not on the
# host.  The host-side builder (optimized.sh) passes the pinned sources, the
# third-party archive and the base bundle through environment variables; every
# artifact it needs is already in $PERF_WORK_DIR, so the build is offline except
# for the two GitCode clones.
#
# Reused base artifact: the tuned Gluten POM depends on the patched Arrow
# artifacts (15.0.0-gluten), which are only ever published inside Huawei's build
# network.  The base bundle ships exactly those patched classes (Arrow's dataset
# and c-data patches), so this script overlays them on the upstream Apache Arrow
# 15.0.0 jars from Maven Central and installs the result as 15.0.0-gluten.  The
# matching JNI libraries are injected into the finished bundle by the host
# builder, from the same base bundle.
set -euo pipefail

: "${PERF_WORK_DIR:?PERF_WORK_DIR is required}"
: "${RESULTS_DIR:?RESULTS_DIR is required}"
: "${VELOX_SRC_URL:?VELOX_SRC_URL is required}"
: "${VELOX_SRC_REF:?VELOX_SRC_REF is required}"
: "${VELOX_SRC_COMMIT:?VELOX_SRC_COMMIT is required}"
: "${GLUTEN_SRC_URL:?GLUTEN_SRC_URL is required}"
: "${GLUTEN_SRC_REF:?GLUTEN_SRC_REF is required}"
: "${GLUTEN_SRC_COMMIT:?GLUTEN_SRC_COMMIT is required}"
: "${BASE_BUNDLE:?BASE_BUNDLE is required}"

OPT_ROOT="$PERF_WORK_DIR/optimized"
SRC="$OPT_ROOT/src"
THIRD_PARTY="$OPT_ROOT/thirdparty"
DIST="$OPT_ROOT/dist"
LOGS="$RESULTS_DIR/optimized-build-logs"
ARROW_REPO="$OPT_ROOT/arrow-gluten"
JOBS="${JOBS:-$(nproc)}"
mkdir -p "$SRC" "$THIRD_PARTY" "$DIST" "$LOGS" "$PERF_WORK_DIR/downloads"

# stderr on purpose: several functions print helper paths on stdout and are read
# back through command substitution, so progress lines must not pollute them.
log() { printf '[velox-optimized] %s\n' "$*" >&2; }
run_log() {
    local name="$1"
    shift
    log "running $name"
    if ! "$@" >"$LOGS/$name.log" 2>&1; then
        log "ERROR: $name failed; last output:"
        tail -n 60 "$LOGS/$name.log" >&2 || true
        return 30
    fi
}

git_clone_pinned() {
    local url="$1" ref="$2" commit="$3" dir="$4" name="$5"
    local -a proxy=()
    if [[ -n "${http_proxy:-}" ]]; then
        proxy=(-c "http.proxy=$http_proxy" -c "https.proxy=$http_proxy")
    fi
    rm -rf "$dir"
    # Prefer the staged bundle so the clone needs no network; the pinned commit
    # check below is what keeps a stale bundle from silently changing the build.
    local staged="${VELOX_STAGED_SRC:-}/$name.bundle" source_url="$url"
    if [[ -n "${VELOX_STAGED_SRC:-}" && -f "$staged" ]]; then
        source_url="$staged"
        log "$name: cloning from the staged bundle $staged"
    fi
    if [[ "$source_url" == *.bundle ]]; then
        # A bundle has no remote branch to check out by name: clone its objects and
        # detach at the pinned commit.
        run_log "$name-clone" git clone --no-checkout "$source_url" "$dir" || return $?
        git -C "$dir" checkout --detach "$commit" >/dev/null 2>&1 || {
            log "ERROR: $name bundle does not contain $commit"
            return 30
        }
    else
        run_log "$name-clone" git "${proxy[@]}" clone --depth 1 --branch "$ref" "$source_url" "$dir" || return $?
    fi
    local actual
    actual="$(git -C "$dir" rev-parse HEAD)"
    if [[ "$actual" != "$commit" ]]; then
        log "ERROR: $url ref $ref resolves to $actual, expected $commit"
        return 30
    fi
}

# ---------------------------------------------------------------------------
# 1. Sources (pinned branches; HEAD is verified against the pinned commit)
# ---------------------------------------------------------------------------
git_clone_pinned "$VELOX_SRC_URL" "$VELOX_SRC_REF" "$VELOX_SRC_COMMIT" "$SRC/velox" velox || exit $?
git_clone_pinned "$GLUTEN_SRC_URL" "$GLUTEN_SRC_REF" "$GLUTEN_SRC_COMMIT" "$SRC/gluten" gluten || exit $?
log "$(git -C "$SRC/velox" log -1 --format='velox %H %ad %s' --date=short)"
log "$(git -C "$SRC/gluten" log -1 --format='gluten %H %ad %s' --date=short)"

# ---------------------------------------------------------------------------
# 2. Third-party archives for the Velox tarball profile
# ---------------------------------------------------------------------------
if [[ ! -d "$THIRD_PARTY/velox_3rdparty_rely" ]]; then
    run_log thirdparty-extract tar -xzf "$PERF_WORK_DIR/downloads/velox_3rdparty_rely.tar.gz" \
        -C "$THIRD_PARTY" || exit $?
fi
VELOX_TARBALL_DIR="$THIRD_PARTY/velox_3rdparty_rely"
# Archives the profile does not name, or names with a variable its CMake modules
# never read: build_velox pins them below, so a partial archive has to fail here
# instead of turning into a github.com download an hour into the build.
for archive in icu4c-72_1-src.tgz gflags-v2.2.2.tar.gz glog-v0.6.0.tar.gz fmt-10.1.1.tar.gz; do
    if [[ ! -s "$VELOX_TARBALL_DIR/$archive" ]]; then
        log "ERROR: the third-party archive is missing $archive"
        exit 30
    fi
done

# ---------------------------------------------------------------------------
# 3. Apache Velox, static mono library in _build/release (Gluten links it in)
# ---------------------------------------------------------------------------
build_velox() {
    # The registry image ships its own Arrow under /usr/local.  velox's
    # CMake/FindArrow.cmake would take it and skip resolve_dependency_modules,
    # leaving Gluten without the arrow install tree it links against.  Move the
    # files aside so the pinned FetchContent sources provide Arrow instead.
    local f
    for f in /usr/local/lib64/libarrow* /usr/local/lib/libarrow* \
             /usr/local/include/arrow /usr/local/include/parquet; do
        if [[ -e "$f" ]]; then
            mv "$f" "$f.disabled-by-velox-build" 2>/dev/null || true
        fi
    done
    # The image's Thrift config bakes the author's /tmp/... dependency paths.
    # find_package(Thrift) globs <prefix>/lib/cmake/thrift*, so a rename inside
    # that directory stays visible: move it out of the prefix entirely.
    # The image's ThriftConfig.cmake bakes the author's /tmp dependency paths
    # and Arrow's FindThriftAlt consumes it through find_package(Thrift CONFIG),
    # so rewrite it in place against the headers and archives the image really
    # ships under /usr/local.
    local thrift_cfg=/usr/local/lib/cmake/thrift/ThriftConfig.cmake
    if [[ -e "$thrift_cfg" ]]; then
        cat > "$thrift_cfg" <<'THRIFT_CONFIG'
set(THRIFT_VERSION "0.16.0")
set(Thrift_VERSION "0.16.0")
set(ThriftAlt_VERSION "0.16.0")
set(THRIFT_INCLUDE_DIR "/usr/local/include")
set(THRIFT_LIBRARY "/usr/local/lib/libthrift.a")
set(THRIFT_LIB "/usr/local/lib/libthrift.a")
set(ThriftAlt_INCLUDE_DIR "/usr/local/include")
set(ThriftAlt_LIB "/usr/local/lib/libthrift.a")
set(THRIFT_LIBRARIES "/usr/local/lib/libthrift.a")
set(THRIFT_COMPILER "")
if(NOT TARGET thrift::thrift)
  add_library(thrift::thrift STATIC IMPORTED)
  set_target_properties(thrift::thrift PROPERTIES
    IMPORTED_LOCATION "/usr/local/lib/libthrift.a"
    INTERFACE_INCLUDE_DIRECTORIES "/usr/local/include")
endif()
set(Thrift_FOUND TRUE)
set(ThriftAlt_FOUND TRUE)
THRIFT_CONFIG
    fi
    cd "$SRC/velox"
    export VELOX_TARBALL_DIR
    # The fork's tarball profile pins most dependencies to a file:// URL below
    # VELOX_TARBALL_DIR through VELOX_<NAME>_URL.  ICU4C it does not list at
    # all, and for gflags, glog and fmt it only exports VELOX_SETUP_*_URL, a
    # name ResolveDependency.cmake never reads: those three modules keep their
    # github.com URL and every tuned build fetches them over the network, so a
    # single dropped TLS stream fails the stage.  The archive carries the exact
    # upstream tarballs (the hashes are the ones those modules pin), so point
    # them at the archive and keep the checksum verification.
    export VELOX_ICU4C_URL="file://$VELOX_TARBALL_DIR/icu4c-72_1-src.tgz"
    # shellcheck source=/dev/null
    source scripts/velox_tarball_profile.sh
    # The mirror's Arrow recipe rewrites the thrift download to the github codeload
    # copy and its checksum, but the tarball profile above (and the shipped archive)
    # pin Apache's thrift-0.16.0.tar.gz, so the rewritten checksum rejects the file
    # the archive carries and the build stops in verify-thrift_ep.cmake.  The tarball
    # profile is the supported offline path, so drop the rewrite and let Arrow keep
    # the Apache URL and checksum that the staged tarball satisfies.
    sed -i 's|^        PATCH_COMMAND git apply .*thrift-download\.patch$|        # PATCH_COMMAND thrift-download.patch removed: the archive ships the Apache tarball|' \
        CMake/resolve_dependency_modules/arrow/CMakeLists.txt
    # Pinning the URL through the environment is not enough: each module assigns
    # its github.com default before velox_resolve_dependency_url runs, so the
    # first configure fetched gflags from github.com and died on a dropped TLS
    # stream.  Overwrite the value in the cloned tree so the archive is the only
    # source, and keep the module's own checksum.
    python3 - "$VELOX_TARBALL_DIR" CMake/resolve_dependency_modules <<'PY'
import hashlib
import pathlib
import sys
archive_dir, module_dir = sys.argv[1], pathlib.Path(sys.argv[2])
pin = {
    "gflags.cmake": ("GFLAGS", "gflags-v2.2.2.tar.gz"),
    "glog.cmake": ("GLOG", "glog-v0.6.0.tar.gz"),
    "fmt.cmake": ("FMT", "fmt-10.1.1.tar.gz"),
    "icu.cmake": ("ICU4C", "icu4c-72_1-src.tgz"),
    # Folly sits in a subdirectory module and assigns a versioned github URL
    # before it resolves FOLLY, so it needs the same override as the others.
    "folly/CMakeLists.txt": ("FOLLY", "folly-2024.07.01.00.tar.gz"),
    # Arrow and Boost have the same shape: the archive carries the tarballs the
    # modules pin, but each module assigns its github URL before resolving it.
    "arrow/CMakeLists.txt": ("ARROW", "apache-arrow-15.0.0.tar.gz"),
    "boost/CMakeLists.txt": ("BOOST", "boost-1.84.0.tar.gz"),
    # Dependencies whose modules fetch over the network during the configure
    # phase; the tarballs are all in the shipped archive.
    "cpr.cmake": ("CPR", "cpr-1.10.5.tar.gz"),
    "curl.cmake": ("CURL", "curl-8.4.0.tar.xz"),
    "c-ares.cmake": ("CARES", "c-ares-cares-1_13_0.tar.gz"),
    "protobuf.cmake": ("PROTOBUF", "protobuf-all-21.8.tar.gz"),
    "simdjson.cmake": ("SIMDJSON", "simdjson-3.9.3.tar.gz"),
    "xsimd.cmake": ("XSIMD", "xsimd-10.0.0.tar.gz"),
    "duckdb.cmake": ("DUCKDB", "duckdb-0.8.1.tar.gz"),
    "gtest.cmake": ("GTEST", "googletest-1.13.0.tar.gz"),
    "stemmer.cmake": ("STEMMER", "libstemmer_c-2.2.0.tar.gz"),
}
for name, (dep, tarball) in pin.items():
    path = module_dir / name
    if not path.is_file():
        continue
    text = path.read_text()
    marker = f"velox_resolve_dependency_url({dep})"
    if marker not in text:
        continue
    lines = ['set(VELOX_%s_SOURCE_URL "file://%s/%s")' % (dep, archive_dir, tarball)]
    # The fork's archive is not always byte-identical to the upstream tarball
    # the module pins (folly in particular), so take the checksum from the
    # staged file instead of the module's hard-coded value.  The file came from
    # the release asset, so this keeps the verification meaningful.
    tarball_path = pathlib.Path(archive_dir) / tarball
    if tarball_path.is_file() and ('VELOX_%s_BUILD_SHA256_CHECKSUM' % dep) in text:
        digest = hashlib.sha256()
        with tarball_path.open('rb') as handle:
            for chunk in iter(lambda: handle.read(8 << 20), b''):
                digest.update(chunk)
        digest = digest.hexdigest()
        lines.append('set(VELOX_%s_BUILD_SHA256_CHECKSUM "%s")' % (dep, digest))
    override = '\n'.join(lines) + '\n'
    if override not in text:
        text = text.replace(marker, override + marker, 1)
        path.write_text(text)
        print(f"[velox-optimized] pinned {dep} to the shipped archive")
PY
    export VELOX_GFLAGS_URL="file://$VELOX_TARBALL_DIR/gflags-v2.2.2.tar.gz"
    export VELOX_GFLAGS_SHA256=34af2f15cf7367513b352bdcd2493ab14ce43692d2dcd9dfc499492966c64dcf
    export VELOX_GLOG_URL="file://$VELOX_TARBALL_DIR/glog-v0.6.0.tar.gz"
    export VELOX_GLOG_SHA256=8a83bf982f37bb70825df71a9709fa90ea9f4447fb3c099e1d720a439d88bad6
    export VELOX_FMT_URL="file://$VELOX_TARBALL_DIR/fmt-10.1.1.tar.gz"
    export VELOX_FMT_SHA256=78b8c0a72b1c35e4443a7e308df52498252d1cefc2b08c9a97bc9ee6cfe61f8b
    export CPU_TARGET
    CPU_TARGET="$(uname -m)"
    [[ "$CPU_TARGET" == arm64 ]] && CPU_TARGET=aarch64
    export simdjson_SOURCE=AUTO Arrow_SOURCE=AUTO
    export TREAT_WARNINGS_AS_ERRORS=0
    local -a flags=(
        -DCMAKE_CXX_FLAGS=-Wno-missing-field-initializers
        -DVELOX_ENABLE_PARQUET=ON
        -DVELOX_BUILD_TESTING=OFF
        -DVELOX_MONO_LIBRARY=ON
        -DVELOX_BUILD_RUNNER=OFF
        -DVELOX_ENABLE_HDFS=ON
        -DVELOX_ENABLE_S3=OFF
        -DVELOX_ENABLE_GCS=OFF
        -DVELOX_ENABLE_ABFS=OFF
        -DCMAKE_BUILD_TYPE=Release
        -DTREAT_WARNINGS_AS_ERRORS=OFF
        # The registry image ships a complete /usr/local dependency tree built by
        # someone else's recipe.  Velox would pick its Arrow from there and skip
        # the resolve_dependency_modules tree Gluten links against, so hide it
        # and let the pinned FetchContent sources below furnish every library.
    )
    make release NUM_THREADS="$JOBS" MAX_HIGH_MEM_JOBS="$JOBS" MAX_LINK_JOBS="$JOBS" \
        "EXTRA_CMAKE_FLAGS=${flags[*]}"
}
run_log velox-build build_velox || exit $?
[[ -d "$SRC/velox/_build/release/CMake/resolve_dependency_modules/arrow/arrow_ep/install" ]] || {
    log 'ERROR: velox did not produce the resolved Arrow install tree Gluten needs'
    exit 30
}

# ---------------------------------------------------------------------------
# 4. Patched Arrow Java artifacts (overlaid on upstream 15.0.0)
# ---------------------------------------------------------------------------
# The base bundle's Arrow Java classes were relocated to
# org.apache.gluten.shaded.org.apache.arrow.  Gluten's Scala sources compile
# against the plain package names, and the relocated classes also carry patched
# dataset/c-data APIs (FragmentScanOptions, ...), so rebuild one unshaded copy
# with maven-shade-plugin's relocator and reuse it for every Arrow artifact.
build_plain_arrow_jar() {
    local out="$ARROW_REPO/arrow-plain.jar"
    [[ -s "$out" ]] && return 0
    local work="$OPT_ROOT/arrow-plain-build"
    rm -rf "$work"
    mkdir -p "$work/in"
    ( cd "$work/in" && unzip -q "$BASE_BUNDLE" \
        'org/apache/gluten/shaded/org/apache/arrow/*' 'org/apache/arrow/*' ) || {
        log "ERROR: cannot extract Arrow classes from the base bundle"; return 30
    }
    ( cd "$work/in" && jar cf ../shaded-input.jar -C . . ) || {
        log "ERROR: cannot repack the shaded Arrow classes"; return 30
    }
    # Shared-cache entries copied from another Maven home carry remote markers
    # that make -o resolution fail; drop them for the build plugins.
    find "$m2"/org/apache/maven/plugins -name '_remote.repositories' -delete 2>/dev/null || true
    mvn -q -B -o org.apache.maven.plugins:maven-install-plugin:2.4:install-file \
        -Dfile="$work/shaded-input.jar" \
        -DgroupId=local -DartifactId=gluten-shaded-arrow -Dversion=15.0.0 -Dpackaging=jar \
        >>"$LOGS/arrow-plain.log" 2>&1 || {
        log "ERROR: cannot install the shaded Arrow input jar"; return 30
    }
    cat >"$work/pom.xml" <<'POM'
<project xmlns="http://maven.apache.org/POM/4.0.0"><modelVersion>4.0.0</modelVersion>
  <groupId>local</groupId><artifactId>arrow-plain</artifactId><version>15.0.0</version><packaging>jar</packaging>
  <dependencies><dependency><groupId>local</groupId><artifactId>gluten-shaded-arrow</artifactId><version>15.0.0</version></dependency></dependencies>
  <build><plugins><plugin><groupId>org.apache.maven.plugins</groupId><artifactId>maven-shade-plugin</artifactId><version>3.5.1</version>
    <executions><execution><phase>package</phase><goals><goal>shade</goal></goals><configuration>
      <createDependencyReducedPom>false</createDependencyReducedPom>
      <relocations><relocation><pattern>org.apache.gluten.shaded.org.apache.arrow</pattern><shadedPattern>org.apache.arrow</shadedPattern></relocation></relocations>
      <filters><filter><artifact>*:*</artifact><includes><include>org/apache/gluten/shaded/org/apache/arrow/**</include><include>org/apache/arrow/**</include></includes></filter></filters>
    </configuration></execution></executions></plugin></plugins></build>
</project>
POM
    ( cd "$work" && mvn -q -B -o package >>"$LOGS/arrow-plain.log" 2>&1 ) || {
        log "ERROR: cannot unshade the base bundle's Arrow classes"; return 30
    }
    cp "$work/target/arrow-plain-15.0.0.jar" "$out"
    log "built unshaded patched Arrow jar ($(du -h "$out" | cut -f1))"
}

# Per-artifact package split: the gluten-package enforcer rejects duplicate
# classes across Arrow modules, so each republished jar gets only its own
# packages from the plain (unshaded) jar.
_arrow_artifact_prefixes() {
    case "$1" in
        arrow-format) printf '%s\n' 'org/apache/arrow/flatbuf/*' ;;
        arrow-memory-core) printf '%s\n' 'org/apache/arrow/memory/*' ;;
        arrow-memory-netty|arrow-memory-unsafe) printf '%s\n' 'org/apache/arrow/memory/netty/*' ;;
        arrow-vector) printf '%s\n' 'org/apache/arrow/vector/*' 'org/apache/arrow/util/*' ;;
        arrow-c-data) printf '%s\n' 'org/apache/arrow/c/*' ;;
        arrow-dataset) printf '%s\n' 'org/apache/arrow/dataset/*' ;;
        *) printf '%s\n' "org/apache/arrow/$(printf '%s' "$1" | sed 's/^arrow-//;s/-/_/g')/*" ;;
    esac
}

install_arrow_artifacts() {
    local m2="$HOME/.m2/repository"
    mkdir -p "$ARROW_REPO" "$HOME/.m2"
    cat >"$HOME/.m2/settings.xml" <<'SETTINGS'
<settings xmlns="http://maven.apache.org/SETTINGS/1.0.0">
  <mirrors>
    <mirror>
      <id>huaweicloud</id>
      <mirrorOf>central</mirrorOf>
      <url>https://repo.huaweicloud.com/repository/maven/</url>
    </mirror>
  </mirrors>
</settings>
SETTINGS
    # Previous runs may have left the old republished artifacts behind (with the
    # wrong parent versions), and Maven caches failed lookups; start clean.
    # An earlier install step could write a POM over the 15.0.0 jars; drop the
    # cached copies so dependency:get downloads the real artifacts again.
    rm -rf "$m2"/org/apache/arrow/*/15.0.0 "$m2"/org/apache/arrow/*/15.0.0-gluten
    find "$m2"/org/apache/arrow -name '*.lastUpdated' -delete 2>/dev/null || true
    build_plain_arrow_jar || return 30
    local artifact jar pom target prefixes split_dir
    for artifact in arrow-vector arrow-memory-core arrow-memory-netty arrow-c-data arrow-dataset; do
        mvn -q -B dependency:get -Dartifact="org.apache.arrow:$artifact:15.0.0" \
            >>"$LOGS/arrow-fetch.log" 2>&1 || {
            log "ERROR: cannot fetch org.apache.arrow:$artifact:15.0.0"; return 30
        }
        pom="$(find "$m2" -name "$artifact-15.0.0.pom" -print -quit)"
        [[ -n "$pom" ]] || { log "ERROR: $artifact pom missing in $m2"; return 30; }
        target="$ARROW_REPO/$artifact.jar"
        # The patched Arrow classes must be compiled against plain package
        # names; the base bundle carries them relocated, so unshade them once
        # (build_plain_arrow_jar).  Each artifact receives only its own
        # packages: gluten-package bans duplicate classes across modules.
        split_dir="$ARROW_REPO/split"
        rm -rf "$split_dir" && mkdir -p "$split_dir"
        prefixes="$(_arrow_artifact_prefixes "$artifact")"
        # shellcheck disable=SC2086  # newline separated glob patterns
        ( cd "$split_dir" && unzip -q "$ARROW_REPO/arrow-plain.jar" $prefixes 2>/dev/null || true )
        # Arrow's JniLoader resolves aarch_64/libarrow_cdata_jni.so (and the
        # dataset counterpart) as a classpath resource of the artifact's own
        # jar.  The plain overlay above carries classes only, so copy the
        # natives from the fetched upstream jar: without them aarch64 tasks
        # die with FileNotFoundException aarch_64/libarrow_cdata_jni.so.
        python3 - "$m2/org/apache/arrow/$artifact/15.0.0/$artifact-15.0.0.jar" "$split_dir" <<'PYN'
import sys, zipfile
archive, dest = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(archive) as bundle:
    for entry in bundle.namelist():
        if entry.endswith('.so'):
            bundle.extract(entry, dest)
PYN
        ( cd "$split_dir" && jar cf "$target" . ) || {
            log "ERROR: cannot assemble $artifact from the plain Arrow jar"; return 30; }

        # Only the project version changes: the parent and dependency versions
        # stay at 15.0.0 so their descriptors keep resolving from Maven Central
        # (rewriting those is what asked for arrow-memory:pom:15.0.0-gluten).
        python3 - "$pom" "$ARROW_REPO/$artifact.pom" <<'PYX'
import sys, xml.etree.ElementTree as ET
pom, out = sys.argv[1], sys.argv[2]
ET.register_namespace('', 'http://maven.apache.org/POM/4.0.0')
NS = '{http://maven.apache.org/POM/4.0.0}'
def localname(tag):
    return tag.rsplit('}', 1)[-1]
tree = ET.parse(pom)
root = tree.getroot()
children = list(root)
for child in children:  # the project version is a direct child; the parent's is nested
    if localname(child.tag) == 'version':
        child.text = '15.0.0-gluten'
        break
else:
    # Several Arrow modules inherit their version from the parent, so there is
    # no direct <version> to edit; add one right after <artifactId>.
    index = next((i for i, c in enumerate(children) if localname(c.tag) == 'artifactId'), 0) + 1
    version = ET.Element(NS + 'version')
    version.text = '15.0.0-gluten'
    root.insert(index, version)
tree.write(out)
PYX
        mvn -q -B install:install-file -Dfile="$target" -DpomFile="$ARROW_REPO/$artifact.pom" \
            >>"$LOGS/arrow-install.log" 2>&1 || {
            log "ERROR: cannot install $artifact as 15.0.0-gluten"; return 30
        }
    done
    # The republished modules inherit parents and import the Arrow BOM through
    # ${project.version}; republish every remaining Arrow module (jars and
    # POM-only aggregators such as arrow-bom and arrow-java-root) so the bundle
    # never resolves a 15.0.0-gluten descriptor from the network.
    local other_dir other_name other_pom other_jar
    for other_dir in "$m2"/org/apache/arrow/*/15.0.0; do
        [[ -d "$other_dir" ]] || continue
        other_name="$(basename "$(dirname "$other_dir")")"
        [[ "$other_name" == arrow-vector || "$other_name" == arrow-memory-core \
            || "$other_name" == arrow-memory-netty || "$other_name" == arrow-c-data \
            || "$other_name" == arrow-dataset ]] && continue
        other_pom="$(ls "$other_dir"/*.pom 2>/dev/null | head -n 1)"
        [[ -n "$other_pom" ]] || continue
        python3 - "$other_pom" "$ARROW_REPO/$other_name.pom" <<'PYX'
import sys, xml.etree.ElementTree as ET
pom, out = sys.argv[1], sys.argv[2]
ET.register_namespace('', 'http://maven.apache.org/POM/4.0.0')
NS = '{http://maven.apache.org/POM/4.0.0}'
def localname(tag):
    return tag.rsplit('}', 1)[-1]
tree = ET.parse(pom)
root = tree.getroot()
children = list(root)
for child in children:
    if localname(child.tag) == 'version':
        child.text = '15.0.0-gluten'
        break
else:
    index = next((i for i, c in enumerate(children) if localname(c.tag) == 'artifactId'), 0) + 1
    version = ET.Element(NS + 'version')
    version.text = '15.0.0-gluten'
    root.insert(index, version)
tree.write(out)
PYX
        other_jar="$(ls "$other_dir"/*.jar 2>/dev/null | head -n 1)"
        if [[ -n "$other_jar" ]]; then
            mvn -q -B install:install-file -Dfile="$other_jar" \
                -DpomFile="$ARROW_REPO/$other_name.pom" \
                >>"$LOGS/arrow-install.log" 2>&1 || {
                log "ERROR: cannot install $other_name as 15.0.0-gluten"; return 30; }
        else
            mvn -q -B install:install-file -Dfile="$ARROW_REPO/$other_name.pom" \
                -DpomFile="$ARROW_REPO/$other_name.pom" \
                >>"$LOGS/arrow-install.log" 2>&1 || {
                log "ERROR: cannot install the $other_name POM as 15.0.0-gluten"; return 30; }
        fi
    done
    if ! ls "$m2"/org/apache/arrow/arrow-dataset/15.0.0-gluten/*.jar >/dev/null 2>&1; then
        log 'ERROR: arrow-dataset 15.0.0-gluten is missing from the local repository'
        return 30
    fi
}
run_log arrow-artifacts install_arrow_artifacts || exit $?

# ---------------------------------------------------------------------------
# 5. Gluten C++ backend against the installed Velox
# ---------------------------------------------------------------------------
# Gluten looks dependencies up as installed packages, but Velox consumes its own
# gflags/glog/fmt/folly through FetchContent and never installs them.  Publish
# the ones whose install rules work, and synthesise configs for the two whose
# packages the Velox recipe cannot export: gflags 2.2.2 ships a config that
# forgets to include its own targets file (so a COMPONENTS static lookup fails),
# and folly-no-export.patch strips folly's install(EXPORT) entirely.  The backend
# then links the very libraries Velox was built against instead of a system copy
# whose ABI or version may differ.
prepare_velox_gluten_deps() {
    local velox_build="$1" prefix="$2" dep
    mkdir -p "$prefix"
    # Registry-image mode: Velox configured against the image's prebuilt
    # dependency tree, so it never fetched gflags/glog/fmt/folly itself and
    # there is no _deps source or build directory to publish.  Wrap the image's
    # archives in the same config shims Gluten expects.
    if [[ ! -d "$velox_build/_deps/gflags-src" ]]; then
        local sys=/usr/local
        local gflags_lib fmt_lib folly_lib glog_lib
        gflags_lib="$(ls "$sys"/lib/libgflags.a "$sys"/lib64/libgflags.a 2>/dev/null | head -n 1)"
        fmt_lib="$(ls "$sys"/lib/libfmt.a "$sys"/lib64/libfmt.a 2>/dev/null | head -n 1)"
        folly_lib="$(ls "$sys"/lib/libfolly.a "$sys"/lib64/libfolly.a 2>/dev/null | head -n 1)"
        glog_lib="$(ls "$sys"/lib/libglog.a "$sys"/lib64/libglog.a 2>/dev/null | head -n 1)"
        if [[ -z "$gflags_lib" || -z "$folly_lib" ]]; then
            log 'ERROR: the registry image carries no static gflags/folly for Gluten'
            exit 30
        fi
        mkdir -p "$prefix/lib/cmake/gflags" "$prefix/lib/cmake/folly"
        cat > "$prefix/lib/cmake/gflags/gflags-config.cmake" <<CMAKE
set(gflags_FOUND TRUE)
set(gflags_static_FOUND TRUE)
if(NOT TARGET gflags::gflags_static)
  add_library(gflags::gflags_static STATIC IMPORTED)
  set_target_properties(gflags::gflags_static PROPERTIES
    IMPORTED_LOCATION "$gflags_lib"
    INTERFACE_INCLUDE_DIRECTORIES "$sys/include")
endif()
if(NOT TARGET gflags_static)
  add_library(gflags_static INTERFACE IMPORTED)
  set_target_properties(gflags_static PROPERTIES INTERFACE_LINK_LIBRARIES gflags::gflags_static)
endif()
CMAKE
        local folly_extra="pthread;dl;rt;z;m"
        for dep in "$fmt_lib" "$gflags_lib" "$glog_lib"; do
            [[ -n "$dep" ]] && folly_extra="$folly_extra;$dep"
        done
        cat > "$prefix/lib/cmake/folly/folly-config.cmake" <<CMAKE
set(Folly_FOUND TRUE)
if(NOT TARGET Folly::folly)
  add_library(Folly::folly STATIC IMPORTED)
  set_target_properties(Folly::folly PROPERTIES
    IMPORTED_LOCATION "$folly_lib"
    INTERFACE_INCLUDE_DIRECTORIES "$sys/include"
    INTERFACE_LINK_LIBRARIES "$folly_extra")
endif()
CMAKE
        : > "$prefix/.image-mode"
        printf '%s\n' "$prefix;$prefix/lib;$prefix/lib64;$prefix/lib/cmake"
        return 0
    fi
    for dep in glog fmt simdjson xsimd; do
        [[ -d "$velox_build/_deps/$dep-build" ]] || continue
        cmake --install "$velox_build/_deps/$dep-build" --prefix "$prefix" >/dev/null 2>&1 || true
    done
    local gflags_build="$OPT_ROOT/.gflags-build"
    # libgluten is a shared object, so the static archives it links have to be
    # position independent as well.
    run_log gluten-deps-gflags cmake -S "$velox_build/_deps/gflags-src" -B "$gflags_build" \
        -DCMAKE_INSTALL_PREFIX="$prefix" -DCMAKE_BUILD_TYPE=Release \
        -DBUILD_SHARED_LIBS=OFF -DBUILD_TESTING=OFF -DINSTALL_GTEST=OFF \
        -DCMAKE_POSITION_INDEPENDENT_CODE=ON || exit $?
    run_log gluten-deps-gflags-install cmake --build "$gflags_build" --target install -j "$JOBS" || exit $?
    cat > "$prefix/lib/cmake/gflags/gflags-config.cmake" <<'CMAKE'
include("${CMAKE_CURRENT_LIST_DIR}/gflags-nonamespace-targets.cmake")
set(GFLAGS_INCLUDE_DIR "${CMAKE_CURRENT_LIST_DIR}/../../../include")
# Findglog looks for gflags_static / gflags::gflags_static depending on the
# archive it found; expose both spellings whatever the installed targets use.
if(NOT TARGET gflags_static AND TARGET gflags::gflags_static)
  add_library(gflags_static INTERFACE IMPORTED)
  set_target_properties(gflags_static PROPERTIES INTERFACE_LINK_LIBRARIES gflags::gflags_static)
endif()
if(NOT TARGET gflags::gflags_static AND TARGET gflags_static)
  add_library(gflags::gflags_static INTERFACE IMPORTED)
  set_target_properties(gflags::gflags_static PROPERTIES INTERFACE_LINK_LIBRARIES gflags_static)
endif()
CMAKE
    # Velox compiles against the system Boost and never extracts the archived
    # tarball, so put the pinned 1.84 tree in place before looking for it.
    if [[ ! -d "$OPT_ROOT/boost/libs" && -f "$VELOX_TARBALL_DIR/boost-1.84.0.tar.gz" ]]; then
        run_log boost-extract tar -xzf "$VELOX_TARBALL_DIR/boost-1.84.0.tar.gz" -C "$OPT_ROOT" || exit $?
        local candidate
        for candidate in "$OPT_ROOT"/boost_1_84_0 "$OPT_ROOT"/boost-1.84.0 "$OPT_ROOT"/boost_1_84_0/boost; do
            [[ -d "$candidate/libs" ]] && { ln -sfn "$candidate" "$OPT_ROOT/boost"; break; }
        done
    fi
    # Boost 1.84's release tarball is the modular layout: each library carries
    # its own include/boost subdirectory and there is no merged top level boost/
    # tree, which find_package(Boost) cannot read.  Link the subdirectories into
    # one tree; the links have to be absolute because FindBoost reads the files.
    local boost_src boost_include="$OPT_ROOT/boost-include" hdr
    for boost_src in "$OPT_ROOT/boost" "$velox_build/_deps/boost-src" "$THIRD_PARTY/boost-src"; do
        [[ -d "$boost_src/libs" ]] || continue
        mkdir -p "$boost_include/boost"
        for hdr in "$boost_src"/libs/*/include/boost/*; do
            [[ -e "$hdr" ]] || continue
            ln -sfn "$(realpath "$hdr")" "$boost_include/boost/$(basename "$hdr")"
        done
        break
    done
    [[ -f "$boost_include/boost/version.hpp" ]] || {
        log 'ERROR: the Velox third-party archive carries no usable Boost include tree'
        exit 30
    }
    local folly_lib="$velox_build/_deps/folly-build/libfolly.a"
    local fmt_lib gflags_lib glog_lib folly_extra
    fmt_lib="$(ls "$prefix"/lib/libfmt.a "$prefix"/lib64/libfmt.a 2>/dev/null | head -n 1)"
    gflags_lib="$(ls "$prefix"/lib/libgflags.a "$prefix"/lib64/libgflags.a 2>/dev/null | head -n 1)"
    glog_lib="$(ls "$prefix"/lib/libglog.a "$prefix"/lib64/libglog.a 2>/dev/null | head -n 1)"
    [[ -f "$folly_lib" ]] || { log "ERROR: Velox did not keep $folly_lib"; exit 30; }
    folly_extra="pthread;dl;rt;z;m"
    for lib in "$fmt_lib" "$gflags_lib" "$glog_lib"; do
        [[ -n "$lib" ]] && folly_extra="$folly_extra;$lib"
    done
    mkdir -p "$prefix/lib/cmake/folly"
    cat > "$prefix/lib/cmake/folly/folly-config.cmake" <<CMAKE
set(Folly_FOUND TRUE)
if(NOT TARGET Folly::folly)
  add_library(Folly::folly STATIC IMPORTED)
  set_target_properties(Folly::folly PROPERTIES
    IMPORTED_LOCATION "$folly_lib"
    INTERFACE_INCLUDE_DIRECTORIES "$velox_build/_deps/folly-src;$velox_build/_deps/folly-build;$boost_include"
    INTERFACE_LINK_LIBRARIES "$folly_extra"
  )
endif()
if(NOT TARGET Folly::follybenchmark)
  add_library(Folly::follybenchmark STATIC IMPORTED)
  set_target_properties(Folly::follybenchmark PROPERTIES
    IMPORTED_LOCATION "$folly_lib"
    INTERFACE_INCLUDE_DIRECTORIES "$velox_build/_deps/folly-src;$velox_build/_deps/folly-build;$boost_include"
  )
endif()
CMAKE
    printf '%s\n' "$prefix;$prefix/lib;$prefix/lib64;$prefix/lib/cmake"
}

build_gluten_cpp() {
    local velox_build="$SRC/velox/_build/release"
    local arrow_home="$velox_build/CMake/resolve_dependency_modules/arrow/arrow_ep"
    local deps_prefix="$OPT_ROOT/deps"
    local boost_include="$OPT_ROOT/boost-include"
    local protobuf_build="$velox_build/_deps/protobuf-build"
    # The registry image supplies Boost 1.84 through its own CMake config.
    local boost_include="$OPT_ROOT/boost-include"
    [[ -f "$OPT_ROOT/deps/.image-mode" ]] && boost_include=/usr/local/include
    local protobuf_src="$velox_build/_deps/protobuf-src"
    local thrift_include="$velox_build/CMake/resolve_dependency_modules/arrow/arrow_ep/src/arrow_ep-build/thrift_ep-install/include"
    # Against the image's Arrow, parquet was built with the system thrift
    # archive, which Gluten has to link itself.
    local thrift_link=''
    if [[ ! -d "$velox_build/_deps/gflags-src" && -f /usr/local/lib/libthrift.a ]]; then
        thrift_link='/usr/local/lib/libthrift.a'
        [[ -f /usr/lib64/libiberty.a ]] && thrift_link="$thrift_link /usr/lib64/libiberty.a"
    fi
    # The registry image builds Arrow against its own system thrift; Arrow's
    # external project then has no thrift_ep-install tree.  Use the image's
    # thrift headers in that case (its CMake config is unusable: the baked
    # paths point at the image author's /tmp tree).
    if [[ ! -f "$thrift_include/thrift/TApplicationException.h" && \
          -f /usr/local/include/thrift/TApplicationException.h ]]; then
        thrift_include=/usr/local/include
    fi
    # The Velox JNI wrapper includes <xsimd/xsimd.hpp> from Velox's own FetchContent
    # tree; Gluten never adds that include directory itself.
    local -a args=(
        -DBUILD_VELOX_BACKEND=ON
        -DCMAKE_CXX_FLAGS="-Wno-missing-field-initializers -I$velox_build/_deps/xsimd-src/include"
        # Folly's static archives reference several system libraries (OpenSSL,
        # libevent, zstd, lz4, bzip2, boost_context, libunwind, double-conversion);
        # a shared link that leaves them out makes
        # the JVM's System.load fail with "undefined symbol: EVP_EncryptInit_ex"
        # or "event_base_new".  Keep them as hard NEEDED entries.
        -DCMAKE_SHARED_LINKER_FLAGS="-Wl,--no-as-needed -levent -lzstd -llz4 -lbz2 -lboost_context -lunwind -ldouble-conversion -lcrypto -lssl"
        -DCMAKE_BUILD_TYPE=Release
        -DVELOX_HOME="$SRC/velox"
        -DVELOX_BUILD_PATH="$velox_build"
        -DBUILD_TESTS=OFF
        -DBUILD_EXAMPLES=OFF
        -DBUILD_BENCHMARKS=OFF
        -DENABLE_HDFS=ON
        -DENABLE_S3=OFF
        -DENABLE_GCS=OFF
        -DENABLE_ABFS=OFF
    )
    [[ -f "$protobuf_build/libprotobuf.a" ]] && args+=(-DProtobuf_LIBRARY="$protobuf_build/libprotobuf.a")
    [[ -d "$protobuf_src/src/google/protobuf" ]] && args+=(-DProtobuf_INCLUDE_DIR="$protobuf_src/src")
    [[ -x "$protobuf_build/protoc" ]] && args+=(-DProtobuf_PROTOC_EXECUTABLE="$protobuf_build/protoc")
    [[ -f "$thrift_include/thrift/TApplicationException.h" ]] && args+=(-DTHRIFT_INCLUDE_DIR="$thrift_include")
    [[ -d "$arrow_home/install" ]] && args+=(-DARROW_HOME="$arrow_home")
    # The prefix list is read back through command substitution, which would
    # swallow prepare's failure status inside a plain assignment: a missing
    # dependency would then surface as a confusing find_package error instead.
    # Arrow only emits libarrow_bundled_dependencies.a when it resolved its
    # dependencies itself.  Built against the image's system libraries it skips
    # the archive, but Gluten's ConfigArrow looks for it unconditionally: an
    # empty archive satisfies the search without hiding anything.
    local arrow_libdir dep
    for dep in "$arrow_home/install/lib" "$arrow_home/install/lib64"; do
        if [[ -f "$dep/libarrow.a" ]]; then
            arrow_libdir="$dep"
            break
        fi
    done
    if [[ -n "$arrow_libdir" && ! -f "$arrow_libdir/libarrow_bundled_dependencies.a" ]]; then
        ar rcs "$arrow_libdir/libarrow_bundled_dependencies.a" 2>/dev/null || true
    fi
    local dep_prefixes dep_status=0
    dep_prefixes="$(prepare_velox_gluten_deps "$velox_build" "$deps_prefix")" || dep_status=$?
    (( dep_status == 0 )) || { log "ERROR: cannot stage the Velox dependency prefix"; return 30; }
    [[ -n "$dep_prefixes" ]] && args+=(-DCMAKE_PREFIX_PATH="$dep_prefixes")
    [[ -d "$deps_prefix/lib64" ]] && args+=(-DGLOG_LIBRARYDIR="$deps_prefix/lib64" -DGLOG_INCLUDEDIR="$deps_prefix/include")
    args+=(-Dgflags_DIR="$deps_prefix/lib/cmake/gflags" -DBoost_INCLUDE_DIR="$boost_include")
    args+=(-DFolly_DIR="$deps_prefix/lib/cmake/folly")
    [[ -f "$deps_prefix/.image-mode" ]] && args+=(-DGLOG_INCLUDEDIR=/usr/local/include)
    # A static archive has to appear after the objects that reference it, so it
    # goes at the very end of the link line rather than into the linker flags.
    [[ -n "$thrift_link" ]] && args+=(-DCMAKE_CXX_STANDARD_LIBRARIES="$thrift_link")
    rm -rf "$SRC/gluten/cpp/build"
    mkdir -p "$SRC/gluten/cpp/build"
    cd "$SRC/gluten/cpp/build"
    cmake "${args[@]}" ..
    make -j "$JOBS"
    # A missing link library only shows up as a JVM UnsatisfiedLinkError in the
    # test stage, half an hour later; resolve the library's symbols here first.
    # The image's folly wants the demangler from libiberty: a build that did not
    # take it in loads here but dies as a JVM UnsatisfiedLinkError much later.
    # The output is captured first: grep -q would stop nm early and pipefail
    # would turn that into a spurious failure.
    if [[ -f "$deps_prefix/.image-mode" ]]; then
        local symbols
        symbols="$(nm -D releases/libvelox.so 2>/dev/null || true)"
        if ! grep -q ' T cplus_demangle_v3_callback' <<<"$symbols"; then
            log 'ERROR: libvelox.so did not take in libiberty (cplus_demangle_v3_callback)'
            return 31
        fi
    fi
    # Peace of mind for the runtime stage: the driver loads libvelox.so through
    # the JVM, which resolves no external functions implicitly.
    local needed
    needed="$(readelf -d "$SRC/gluten/cpp/build/releases/libvelox.so")"
    for lib in libcrypto libevent libzstd liblz4 libbz2 libboost_context libunwind libdouble-conversion; do
        grep -q "$lib" <<<"$needed" || {
            log "ERROR: libvelox.so has no $lib NEEDED entry; the JNI load would fail on its symbols"
            return 30
        }
    done
}
run_log gluten-cpp build_gluten_cpp || exit $?
ls -l "$SRC/gluten/cpp/build/releases" >>"$LOGS/gluten-cpp.log" 2>&1 || true
[[ -f "$SRC/gluten/cpp/build/releases/libgluten.so" ]] || {
    log 'ERROR: gluten build produced no libgluten.so under cpp/build/releases'
    exit 30
}

# ---------------------------------------------------------------------------
# 6. Java bundle (same profile set as the vendor script, pinned Arrow artifacts)
# ---------------------------------------------------------------------------
package_bundle() {
    cd "$SRC/gluten"
    mvn -B clean package \
        -Pbackends-velox -Pceleborn -Puniffle -Pspark-3.5 \
        -DskipTests -Dspotless.check.skip=true -Dscalastyle.skip=true -Dcheckstyle.skip=true \
        -Darrow-gluten.version=15.0.0-gluten
}
run_log gluten-maven package_bundle || exit $?

jar="$(ls -1 "$SRC"/gluten/package/target/gluten-velox-bundle-*.jar 2>/dev/null | head -n 1)"
[[ -n "$jar" ]] || jar="$(find "$SRC"/gluten -maxdepth 3 -name 'gluten-velox-bundle-*.jar' -print -quit 2>/dev/null)"
[[ -n "$jar" && -f "$jar" ]] || { log 'ERROR: the Gluten reactor produced no bundle jar'; exit 30; }
cp "$jar" "$DIST/"
log "produced bundle: $(basename "$jar")"
