#!/usr/bin/env bash
# ==============================================================================
# RocksDB 6.26.1 调优版（鲲鹏五特性补丁）
# ------------------------------------------------------------------------------
# 调优输入：https://gitcode.com/boostkit/rocksdb/tree/master/src/rocksdb-6.26.1
# 只在上游 v6.26.1 源码上追加 feature-patches 中的 5 个补丁，构建命令、YCSB 版本、
# 测试参数、数据规模和指标全部沿用基础版（scripts/builders/base.sh）。
# 构建位置与基础版一致：在 Runner 宿主机编译 JNI JAR 和 YCSB 绑定，测试在容器内。
# ==============================================================================
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"
source "${SCRIPT_DIR}/scripts/builders/base.sh"

ROCKSDB_OPTIMIZATION_REPOSITORY="${ROCKSDB_OPTIMIZATION_REPOSITORY:-https://gitcode.com/boostkit/rocksdb.git}"
ROCKSDB_OPTIMIZATION_COMMIT="${ROCKSDB_OPTIMIZATION_COMMIT:-b849747f2cd865fe86ac7591170d8ab750b634d2}"
ROCKSDB_OPTIMIZATION_PATCH_SUBDIR="${ROCKSDB_OPTIMIZATION_PATCH_SUBDIR:-src/rocksdb-6.26.1/feature-patches}"
ROCKSDB_OPTIMIZATION_OFFLINE_DIR="${ROCKSDB_OPTIMIZATION_OFFLINE_DIR:-/home/runner/software/rocksdb}"
# 文件名与 SHA-256 按 boostkit/rocksdb master 的实际补丁文件核验；内容变化时构建失败。
ROCKSDB_OPTIMIZATION_PATCHES=(
    "0001_prefetch_opt.patch:870ad9f673b8f5a96dd2cc0d5a31211a5984de9317b7676852522e4acf6fbc4a"
    "0002_crc32c_opt.patch:235438978773216e17ea62f39b0e07824ea4e2df1e69466a465d433965b72030"
    "0003_bloomfilter_opt.patch:9511b4ce4d7528f8e671d8dcd5540af619763db5ea36c4e97d43589c9c047f34"
    "0004_dynamic_capacity_opt.patch:d0167b84af4e850afb236cbe995f5d1a53dc4816c71037db1c9644aa90b34dd5"
    "0005_fix_hashsearch_problem.patch:f1f0bd2e3dd0b90719dae957bde140900b50652daa3ca02dc80e5db0493eb2e9"
)

ROCKSDB_OPTIMIZATION_ACTUAL_COMMIT=""
ROCKSDB_OPTIMIZATION_PIN_VERIFIED=0
ROCKSDB_OPTIMIZATION_SVE2_ENABLED=0
ROCKSDB_OPTIMIZATION_SVE2_SYMBOL="not-applicable"

rocksdb_optimized_patch_dir() {
    printf '%s\n' "${PERF_WORK_DIR}/optimization-patches"
}

rocksdb_optimized_copy_patch() {
    local source_dir="$1" patch_name="$2" expected_sha="$3" target_dir="$4" actual_sha
    if [[ ! -s "${source_dir}/${patch_name}" ]]; then
        log_message "ERROR: optimization patch is missing: ${source_dir}/${patch_name}"
        return 40
    fi
    cp -- "${source_dir}/${patch_name}" "${target_dir}/${patch_name}" || return 40
    actual_sha="$(sha256sum "${target_dir}/${patch_name}")"
    if [[ "${actual_sha%% *}" != "${expected_sha}" ]]; then
        log_message "ERROR: optimization patch checksum mismatch: ${patch_name}"
        return 40
    fi
    printf '%s %s\n' "${patch_name}" "${expected_sha}" >> "$(rocksdb_optimized_patch_dir)/SHA256SUMS"
}

# 获取调优补丁：优先读取 Runner 预置目录，缺失时从 boostkit/rocksdb 稀疏克隆。
rocksdb_optimized_fetch_patches() {
    local patch_dir entry patch_name expected_sha offline_dir clone_dir
    patch_dir="$(rocksdb_optimized_patch_dir)"
    rm -rf -- "${patch_dir}"
    mkdir -p "${patch_dir}"

    offline_dir="${ROCKSDB_OPTIMIZATION_OFFLINE_DIR}/rocksdb-6.26.1-feature-patches"
    if [[ -d "${offline_dir}" ]]; then
        log_message "using preseeded optimization patches: ${offline_dir}"
        for entry in "${ROCKSDB_OPTIMIZATION_PATCHES[@]}"; do
            rocksdb_optimized_copy_patch "${offline_dir}" "${entry%%:*}" "${entry##*:}" "${patch_dir}" || return $?
        done
        ROCKSDB_OPTIMIZATION_ACTUAL_COMMIT="preseeded"
        return 0
    fi

    clone_dir="${PERF_WORK_DIR}/optimization-repository"
    rm -rf -- "${clone_dir}"
    log_message "cloning optimization patches from ${ROCKSDB_OPTIMIZATION_REPOSITORY}"
    if ! with_network_proxy git clone --depth 1 --filter=blob:none --sparse \
        "${ROCKSDB_OPTIMIZATION_REPOSITORY}" "${clone_dir}"; then
        log_message "ERROR: failed to clone ${ROCKSDB_OPTIMIZATION_REPOSITORY}"
        return 40
    fi
    if ! with_network_proxy git -C "${clone_dir}" sparse-checkout set "${ROCKSDB_OPTIMIZATION_PATCH_SUBDIR}"; then
        log_message "ERROR: failed to check out ${ROCKSDB_OPTIMIZATION_PATCH_SUBDIR}"
        return 40
    fi
    if ! git -C "${clone_dir}" cat-file -e "${ROCKSDB_OPTIMIZATION_COMMIT}^{commit}" 2>/dev/null; then
        log_message "pinned commit is outside the shallow clone; fetching it explicitly"
        with_network_proxy git -C "${clone_dir}" fetch --depth 1 origin "${ROCKSDB_OPTIMIZATION_COMMIT}" || true
    fi
    if git -C "${clone_dir}" cat-file -e "${ROCKSDB_OPTIMIZATION_COMMIT}^{commit}" 2>/dev/null; then
        git -C "${clone_dir}" checkout --detach "${ROCKSDB_OPTIMIZATION_COMMIT}" || return 40
        ROCKSDB_OPTIMIZATION_PIN_VERIFIED=1
    else
        log_message "WARNING: pinned commit ${ROCKSDB_OPTIMIZATION_COMMIT} is unavailable; using the branch tip and verifying patch checksums"
    fi
    ROCKSDB_OPTIMIZATION_ACTUAL_COMMIT="$(git -C "${clone_dir}" rev-parse HEAD)" || return 40

    for entry in "${ROCKSDB_OPTIMIZATION_PATCHES[@]}"; do
        rocksdb_optimized_copy_patch "${clone_dir}/${ROCKSDB_OPTIMIZATION_PATCH_SUBDIR}" \
            "${entry%%:*}" "${entry##*:}" "${patch_dir}" || return $?
    done
    log_message "optimization patches are ready (repository commit ${ROCKSDB_OPTIMIZATION_ACTUAL_COMMIT})"
}

rocksdb_optimized_apply_patches() {
    local patch_dir entry patch_name patch_path stat
    patch_dir="$(rocksdb_optimized_patch_dir)"
    for entry in "${ROCKSDB_OPTIMIZATION_PATCHES[@]}"; do
        patch_name="${entry%%:*}"
        patch_path="${patch_dir}/${patch_name}"
        log_message "applying ${patch_name}"
        if ! git -C "${SOURCE_DIR}" apply --check --whitespace=nowarn "${patch_path}"; then
            log_message "ERROR: ${patch_name} does not apply to RocksDB ${SOFTWARE_VERSION}"
            return 40
        fi
        if ! git -C "${SOURCE_DIR}" apply --whitespace=nowarn "${patch_path}"; then
            log_message "ERROR: failed to apply ${patch_name}"
            return 40
        fi
    done
    stat="$(git -C "${SOURCE_DIR}" diff --stat | tail -n 1)"
    log_message "optimization patches applied: ${stat}"
}

rocksdb_optimized_require_marker() {
    local relative_path="$1" pattern="$2" description="$3"
    if [[ ! -s "${SOURCE_DIR}/${relative_path}" ]] || \
       ! grep -Eq -- "${pattern}" "${SOURCE_DIR}/${relative_path}"; then
        log_message "ERROR: ${description} is not present in ${relative_path}"
        return 40
    fi
}

# 逐个补丁确认关键代码已进入本次源码副本，避免“补丁名对、内容没生效”。
rocksdb_optimized_verify_patches_applied() {
    rocksdb_optimized_require_marker "memtable/inlineskiplist.h" \
        "prfm pldl1keep" "prefetch optimization" || return 40
    rocksdb_optimized_require_marker "util/crc32c.cc" \
        "HAVE_ARMCRC_SVE2" "CRC32C SVE2 optimization" || return 40
    if [[ ! -s "${SOURCE_DIR}/util/crc32c_p8c10.S" ]] || \
       ! grep -q -- "crc32c_p8c10.S" "${SOURCE_DIR}/src.mk"; then
        log_message "ERROR: CRC32C SVE2 assembly source is not wired into the build"
        return 40
    fi
    rocksdb_optimized_require_marker "util/bloom_impl.h" \
        "sve2_available" "BloomFilter SVE2 optimization" || return 40
    rocksdb_optimized_require_marker "include/rocksdb/advanced_options.h" \
        "autumn_c" "dynamic capacity optimization" || return 40
    rocksdb_optimized_require_marker "table/block_based/hash_index_reader.cc" \
        "table_prefix_extractor" "HashSearch optimization" || return 40
}

# 解析 JDK 11，结果写入 ROCKSDB_OPTIMIZED_JAVA_HOME。
rocksdb_optimized_resolve_java_home() {
    local java_binary java_home
    java_binary="$(command -v javac 2>/dev/null || true)"
    java_home=""
    if [[ -n "${java_binary}" ]]; then
        java_binary="$(readlink -f "${java_binary}")"
        java_home="$(dirname "$(dirname "${java_binary}")")"
    fi
    if [[ ! -x "${java_home}/bin/java" || "$("${java_home}/bin/javac" -version 2>&1)" != javac\ 11.* ]]; then
        java_binary="$(rpm -ql java-11-openjdk-devel 2>/dev/null | sed -n '/\/bin\/javac$/p' | head -1 || true)"
        if [[ -z "${java_binary}" ]]; then
            log_message "ERROR: a complete JDK 11 is required for upstream RocksDB/YCSB"
            return 40
        fi
        java_home="$(dirname "$(dirname "${java_binary}")")"
    fi
    if [[ ! -x "${java_home}/bin/java" || "$("${java_home}/bin/javac" -version 2>&1)" != javac\ 11.* ]]; then
        log_message "ERROR: selected JDK is not Java 11: ${java_home}"
        return 40
    fi
    ROCKSDB_OPTIMIZED_JAVA_HOME="${java_home}"
}

rocksdb_optimized_build_jar() {
    local build_log="${RESULTS_DIR}/optimized-build.log"
    log_message "building patched RocksDB JNI; compile log: ${build_log}"
    : > "${build_log}"
    if ! (cd "${SOURCE_DIR}" && PORTABLE=1 DEBUG_LEVEL=0 \
        with_network_proxy make rocksdbjava -j"$(nproc)" V=1 \
        DISABLE_WARNING_AS_ERROR=1 DISABLE_JEMALLOC=1) >> "${build_log}" 2>&1; then
        log_message "ERROR: patched rocksdbjava build failed; see ${build_log}"
        tail -n 40 "${build_log}" || true
        return 40
    fi
    if [[ "${EXPECTED_ARCH}" == "aarch64" ]]; then
        # 只有编译器接受 SVE2 选项时 Makefile 才会把补丁的汇编目标编进库。
        if ! grep -q -- "crc32c_p8c10.S" "${build_log}" || \
           ! grep -q -- "sve2-aes" "${build_log}"; then
            log_message "ERROR: the build did not compile the CRC32C SVE2 assembly with SVE2 flags"
            return 40
        fi
        ROCKSDB_OPTIMIZATION_SVE2_ENABLED=1
    fi
}

# 运行时探针：加载打完补丁的 JNI 库，写入/回读 4 KiB value（触发 1 KiB 以上的 CRC32C），
# 并在 aarch64 上确认 SVE2 汇编符号已链接进库。
rocksdb_optimized_probe_runtime() {
    local jar_path="$1" probe_dir="${PERF_WORK_DIR}/optimized-probe" library
    rm -rf -- "${probe_dir}"
    mkdir -p "${probe_dir}"
    library="${probe_dir}/librocksdbjni-linux64.so"
    if ! python3 - "${jar_path}" "${library}" <<'PY'
import sys
import zipfile

jar, target = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(jar) as archive:
    matches = [name for name in archive.namelist() if name.endswith(".so")]
    if not matches:
        raise SystemExit("no shared library in " + jar)
    with open(target, "wb") as handle:
        handle.write(archive.read(matches[0]))
PY
    then
        log_message "ERROR: cannot extract the JNI library from ${jar_path}"
        return 40
    fi
    if [[ ! -s "${library}" ]]; then
        log_message "ERROR: the JNI JAR does not contain a shared library"
        return 40
    fi
    if grep -aq -- "crc32c_sve_vector_length_asm" "${library}"; then
        ROCKSDB_OPTIMIZATION_SVE2_SYMBOL="present"
        log_message "SVE2 assembly symbol is present in the JNI library"
    else
        ROCKSDB_OPTIMIZATION_SVE2_SYMBOL="not-readable"
        log_message "WARNING: SVE2 symbol name is not readable in the JNI library; keeping the compile-log evidence"
    fi

    cat > "${probe_dir}/RocksdbOptimizedProbe.java" <<'JAVA'
import java.nio.charset.StandardCharsets;
import org.rocksdb.FlushOptions;
import org.rocksdb.Options;
import org.rocksdb.RocksDB;

public final class RocksdbOptimizedProbe {
  public static void main(String[] args) throws Exception {
    RocksDB.loadLibrary();
    final int records = 2000;
    final int valueBytes = 4096;
    final byte[] value = new byte[valueBytes];
    for (int i = 0; i < valueBytes; i++) {
      value[i] = (byte) (i % 251);
    }
    try (Options options = new Options().setCreateIfMissing(true);
         RocksDB db = RocksDB.open(options, args[0])) {
      for (int i = 0; i < records; i++) {
        db.put(("probe-key-" + i).getBytes(StandardCharsets.UTF_8), value);
      }
      try (FlushOptions flush = new FlushOptions().setWaitForFlush(true)) {
        db.flush(flush);
      }
      for (int i = 0; i < records; i += 97) {
        final byte[] actual = db.get(("probe-key-" + i).getBytes(StandardCharsets.UTF_8));
        if (actual == null || actual.length != valueBytes) {
          throw new IllegalStateException("probe read verification failed for key " + i);
        }
        for (int b = 0; b < valueBytes; b++) {
          if (actual[b] != value[b]) {
            throw new IllegalStateException("probe value mismatch at key " + i);
          }
        }
      }
    }
    System.out.println("rocksdb-optimized-probe: ok");
  }
}
JAVA
    if ! "${JAVA_HOME}/bin/javac" -cp "${jar_path}" -d "${probe_dir}" \
        "${probe_dir}/RocksdbOptimizedProbe.java"; then
        log_message "ERROR: failed to compile the optimized runtime probe"
        return 40
    fi
    if ! "${JAVA_HOME}/bin/java" -cp "${jar_path}:${probe_dir}" RocksdbOptimizedProbe \
        "${probe_dir}/db"; then
        log_message "ERROR: the optimized runtime probe failed"
        return 40
    fi
    rm -rf -- "${probe_dir}/db"
}

rocksdb_optimized_write_provenance() {
    local upstream_commit="$1" build_command="$2" patches_json
    patches_json="$(python3 - "$(rocksdb_optimized_patch_dir)/SHA256SUMS" <<'PY'
import json
import sys

records = []
with open(sys.argv[1], encoding="utf-8") as handle:
    for line in handle:
        line = line.strip()
        if not line:
            continue
        name, digest = line.split()
        records.append({"name": name, "sha256": digest})
print(json.dumps(records))
PY
)" || return 40

    RESULTS_DIR="${RESULTS_DIR}" \
    ROCKSDB_OPT_REPOSITORY="${ROCKSDB_OPTIMIZATION_REPOSITORY}" \
    ROCKSDB_OPT_PIN="${ROCKSDB_OPTIMIZATION_COMMIT}" \
    ROCKSDB_OPT_PIN_VERIFIED="${ROCKSDB_OPTIMIZATION_PIN_VERIFIED}" \
    ROCKSDB_OPT_ACTUAL="${ROCKSDB_OPTIMIZATION_ACTUAL_COMMIT}" \
    ROCKSDB_OPT_PATCH_SUBDIR="${ROCKSDB_OPTIMIZATION_PATCH_SUBDIR}" \
    ROCKSDB_OPT_PATCHES="${patches_json}" \
    ROCKSDB_OPT_UPSTREAM="${ROCKSDB_REPOSITORY}" \
    ROCKSDB_OPT_TAG="v${SOFTWARE_VERSION#v}" \
    ROCKSDB_OPT_UPSTREAM_COMMIT="${upstream_commit}" \
    ROCKSDB_OPT_BUILD_COMMAND="${build_command}" \
    ROCKSDB_OPT_SVE2="${ROCKSDB_OPTIMIZATION_SVE2_ENABLED}" \
    ROCKSDB_OPT_SVE2_SYMBOL="${ROCKSDB_OPTIMIZATION_SVE2_SYMBOL}" \
    python3 - <<'PY'
import json
import os
import platform
import subprocess


def command_output(*args):
    try:
        return subprocess.run(args, check=False, capture_output=True, text=True).stdout.strip().splitlines()[0]
    except (OSError, IndexError):
        return "unknown"


payload = {
    "variant": "optimized",
    "optimization": {
        "description": "RocksDB 6.26.1 Kunpeng feature patches (prefetch, CRC32C SVE2, BloomFilter SVE2, dynamic capacity, HashSearch)",
        "repository": os.environ["ROCKSDB_OPT_REPOSITORY"],
        "requested_commit": os.environ["ROCKSDB_OPT_PIN"],
        "pinned_commit_verified": os.environ["ROCKSDB_OPT_PIN_VERIFIED"] == "1",
        "resolved_commit": os.environ["ROCKSDB_OPT_ACTUAL"],
        "patch_subdir": os.environ["ROCKSDB_OPT_PATCH_SUBDIR"],
        "patches": json.loads(os.environ["ROCKSDB_OPT_PATCHES"]),
    },
    "upstream": {
        "repository": os.environ["ROCKSDB_OPT_UPSTREAM"],
        "tag": os.environ["ROCKSDB_OPT_TAG"],
        "commit": os.environ["ROCKSDB_OPT_UPSTREAM_COMMIT"],
    },
    "build": {
        "command": os.environ["ROCKSDB_OPT_BUILD_COMMAND"],
        "sve2_enabled": os.environ["ROCKSDB_OPT_SVE2"] == "1",
        "gcc": command_output("gcc", "--version"),
        "java": command_output("javac", "-version"),
        "architecture": platform.machine(),
    },
    "verification": {
        "patch_markers": "verified",
        "sve2_object_compiled": os.environ["ROCKSDB_OPT_SVE2"] == "1",
        "sve2_symbol_probe": os.environ["ROCKSDB_OPT_SVE2_SYMBOL"],
        "runtime_probe": "passed",
    },
}
path = os.path.join(os.environ["RESULTS_DIR"], "build_provenance.json")
with open(path, "w", encoding="utf-8") as handle:
    json.dump(payload, handle, ensure_ascii=False, indent=2)
    handle.write("\n")
print(path)
PY
}

build_rocksdb_optimized() {
    local java_home actual_version major minor patch jar_path distribution_archive
    local upstream_commit build_command

    initialize_runtime || return $?
    install_rocksdb_dependencies || return $?
    rocksdb_optimized_resolve_java_home || return $?
    java_home="${ROCKSDB_OPTIMIZED_JAVA_HOME}"
    printf '%s\n' "${java_home}" > "${PERF_WORK_DIR}/java-home.txt"
    export JAVA_HOME="${java_home}"
    export PATH="${JAVA_HOME}/bin:${PATH}"
    export MAVEN_OPTS="${MAVEN_OPTS:-} -Dmaven.repo.local=${MAVEN_REPO_DIR} -Drocksdb.version=${SOFTWARE_VERSION}"
    python3 "${SCRIPT_DIR}/scripts/write_maven_settings.py" "${MAVEN_SETTINGS_FILE}" || return 30

    rocksdb_optimized_fetch_patches || return $?

    rm -rf -- "${SOURCE_DIR}" "${YCSB_SOURCE_DIR}" "${YCSB_DIST_DIR}"
    log_message "cloning upstream RocksDB v${SOFTWARE_VERSION#v} from ${ROCKSDB_REPOSITORY}"
    if ! with_network_proxy git clone --branch "v${SOFTWARE_VERSION#v}" --depth 1 \
        "${ROCKSDB_REPOSITORY}" "${SOURCE_DIR}"; then
        log_message "ERROR: failed to clone RocksDB v${SOFTWARE_VERSION#v}"
        return 40
    fi
    upstream_commit="$(git -C "${SOURCE_DIR}" rev-parse HEAD)" || return 40

    rocksdb_optimized_apply_patches || return $?
    rocksdb_optimized_verify_patches_applied || return $?

    rocksdb_optimized_build_jar || return $?

    major="$(sed -nE 's/^#define[[:space:]]+ROCKSDB_MAJOR[[:space:]]+([0-9]+).*/\1/p' "${SOURCE_DIR}/include/rocksdb/version.h")"
    minor="$(sed -nE 's/^#define[[:space:]]+ROCKSDB_MINOR[[:space:]]+([0-9]+).*/\1/p' "${SOURCE_DIR}/include/rocksdb/version.h")"
    patch="$(sed -nE 's/^#define[[:space:]]+ROCKSDB_PATCH[[:space:]]+([0-9]+).*/\1/p' "${SOURCE_DIR}/include/rocksdb/version.h")"
    actual_version="${major}.${minor}.${patch}"
    if [[ "${actual_version}" != "${SOFTWARE_VERSION#v}" ]]; then
        log_message "ERROR: built RocksDB is ${actual_version}, expected ${SOFTWARE_VERSION}"
        return 40
    fi
    jar_path="${SOURCE_DIR}/java/target/rocksdbjni-${actual_version}-linux64.jar"
    if [[ ! -s "${jar_path}" ]]; then
        log_message "ERROR: architecture-specific RocksDB JNI JAR is missing: ${jar_path}"
        return 40
    fi

    rocksdb_optimized_probe_runtime "${jar_path}" || return $?

    log_message "installing the patched JNI JAR into this task's private Maven repository"
    if ! mvn -B -s "${MAVEN_SETTINGS_FILE}" install:install-file \
        -Dfile="${jar_path}" -DgroupId=org.rocksdb -DartifactId=rocksdbjni \
        -Dversion="${actual_version}" -Dpackaging=jar -DgeneratePom=true; then
        log_message "ERROR: failed to install the patched RocksDB JNI JAR"
        return 40
    fi

    log_message "cloning unmodified YCSB revision ${YCSB_REVISION}"
    if ! with_network_proxy git clone --filter=blob:none "${YCSB_REPOSITORY}" "${YCSB_SOURCE_DIR}" || \
       ! with_network_proxy git -C "${YCSB_SOURCE_DIR}" checkout --detach "${YCSB_REVISION}"; then
        log_message "ERROR: failed to check out the documented YCSB revision"
        return 40
    fi
    if [[ "$(git -C "${YCSB_SOURCE_DIR}" rev-parse HEAD)" != "${YCSB_REVISION}" ]]; then
        log_message "ERROR: YCSB revision verification failed"
        return 40
    fi
    log_message "building the original YCSB RocksDB binding against the patched JNI JAR"
    if ! (cd "${YCSB_SOURCE_DIR}" && mvn -B -s "${MAVEN_SETTINGS_FILE}" \
        -pl site.ycsb:rocksdb-binding -am clean package -DskipTests \
        -Drocksdb.version="${actual_version}"); then
        log_message "ERROR: YCSB RocksDB binding build failed"
        return 40
    fi
    distribution_archive="${YCSB_SOURCE_DIR}/rocksdb/target/ycsb-rocksdb-binding-0.18.0-SNAPSHOT.tar.gz"
    if [[ ! -s "${distribution_archive}" ]]; then
        log_message "ERROR: YCSB RocksDB binding distribution is missing"
        return 40
    fi
    mkdir -p "${YCSB_DIST_DIR}"
    if ! tar -xzf "${distribution_archive}" -C "${YCSB_DIST_DIR}" --strip-components=1; then
        log_message "ERROR: failed to extract YCSB RocksDB binding distribution"
        return 40
    fi
    if [[ ! -s "${YCSB_DIST_DIR}/bin/ycsb" || ! -s "${YCSB_DIST_DIR}/lib/rocksdbjni-${actual_version}.jar" ]]; then
        log_message "ERROR: YCSB distribution does not contain the expected launcher and JNI JAR"
        return 40
    fi
    if ! cmp -s "${jar_path}" "${YCSB_DIST_DIR}/lib/rocksdbjni-${actual_version}.jar"; then
        log_message "ERROR: YCSB distribution JNI JAR differs from the patched RocksDB JAR"
        return 40
    fi

    build_command="PORTABLE=1 DEBUG_LEVEL=0 make rocksdbjava -j\$(nproc) V=1 DISABLE_WARNING_AS_ERROR=1 DISABLE_JEMALLOC=1"
    rocksdb_optimized_write_provenance "${upstream_commit}" "${build_command}" || return 40
    printf '%s\n' "${actual_version}" > "${PERF_ACTUAL_VERSION_FILE}"
}
