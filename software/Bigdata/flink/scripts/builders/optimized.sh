#!/usr/bin/env bash
# Optimized (Kunpeng OmniStream) variant for Flink 1.16.3.
#
# 基础版跑原版 Apache Flink；调优版在同一套 Flink/Nexmark 上使能 OmniStream 1.4.0：
# 把发布包里的 flink-tnel adaptor jar 放进 $FLINK_HOME/lib，把 libtnel.so 与
# OmniOperator 运行库装到本次任务私有目录，并在 flink-conf.yaml 里补上
# java.library.path / omni.taskmanager.binaryfiles。测试命令、数据、场景和指标
# 解析与基础版完全相同，只有执行引擎换成了 native。
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"
source "${SCRIPT_DIR}/scripts/builders/base.sh"

# OmniStream 1.4.0 Release 只发布 aarch64 产物：包内是 openEuler24.03_JDK8 的
# aarch64 ELF（包含 JNI 库与 OmniOperator 运行库），x86_64 上没有对应实现，
# 因此调优版在别的架构上直接返回 30，不退化成基础版。
omnistream_require_architecture() {
    local runner_arch
    runner_arch="$(uname -m)"
    case "${runner_arch}" in
        amd64) runner_arch=x86_64 ;;
        arm64) runner_arch=aarch64 ;;
    esac
    if [[ "${EXPECTED_ARCH}" != aarch64 || "${runner_arch}" != aarch64 ]]; then
        log_message "ERROR: OmniStream ${OMNI_VERSION} publishes aarch64 artifacts only;" \
            "requested ${EXPECTED_ARCH} on a ${runner_arch} runner"
        return 30
    fi
}

# readelf 用来确认拿到的是 aarch64 ELF；最小化 openEuler 镜像未必带 binutils，
# 缺失时按基础版同样的方式用 dnf 补装（root 直接执行，否则 sudo -n）。
omnistream_ensure_verification_tools() {
    local -a dnf_options=()
    command -v readelf >/dev/null 2>&1 && return 0
    [[ -z "${PERF_PROXY:-}" ]] || dnf_options+=("--setopt=proxy=${PERF_PROXY}")
    log_message 'installing binutils for the OmniStream ELF check'
    if [[ "$(id -u)" -eq 0 ]]; then
        dnf "${dnf_options[@]+"${dnf_options[@]}"}" install -y binutils || return 30
    elif command -v sudo >/dev/null 2>&1; then
        sudo -n dnf "${dnf_options[@]+"${dnf_options[@]}"}" install -y binutils || return 30
    else
        log_message 'ERROR: readelf is missing and installing binutils requires root or passwordless sudo'
        return 30
    fi
    command -v readelf >/dev/null 2>&1 || { log_message 'ERROR: readelf is still unavailable'; return 30; }
}

omnistream_verify_archive() {
    local archive="$1" checksum="$2" name="$3"
    if [[ ! -s "${archive}" ]]; then
        log_message "ERROR: ${name} is missing: ${archive}"
        return 30
    fi
    if ! printf '%s  %s\n' "${checksum}" "${archive}" | sha256sum -c - >/dev/null 2>&1; then
        log_message "ERROR: ${name} does not match the published SHA-256 ${checksum}: ${archive}"
        return 30
    fi
    log_message "${name} matches the published SHA-256"
}

# 取包顺序固定为：公共离线目录 /home/runner/software/flink → 本次任务目录 →
# 官方 release 下载。两条本地路径都按同一个 SHA-256 校验，下载失败不降级跳过。
omnistream_locate_archive() {
    local name="$1" checksum="$2" offline target
    OMNI_ARCHIVE_PATH=""
    offline="${OMNI_OFFLINE_DIR}/${name}"
    target="${PERF_WORK_DIR}/${name}"
    if [[ -s "${offline}" ]]; then
        log_message "using offline archive: ${offline}"
        omnistream_verify_archive "${offline}" "${checksum}" "${name}" || return $?
        OMNI_ARCHIVE_PATH="${offline}"
        return 0
    fi
    if [[ ! -s "${target}" ]]; then
        log_message "downloading ${name} from ${OMNI_BASE_URL}"
        rm -f "${target}.part"
        with_network_proxy curl -fL --retry 3 --connect-timeout 30 --max-time 3600 \
            -o "${target}.part" "${OMNI_BASE_URL}/${name}" || {
            rm -f "${target}.part"
            log_message "ERROR: could not download ${name}"
            return 30
        }
        mv -f "${target}.part" "${target}" || return 30
    fi
    omnistream_verify_archive "${target}" "${checksum}" "${name}" || return $?
    OMNI_ARCHIVE_PATH="${target}"
}

omnistream_extract_release() {
    local archive="$1" stage
    stage="${PERF_WORK_DIR}/omnistream-stage"
    rm -rf "${stage}" "${OMNI_DIR}"
    mkdir -p "${stage}" || return 30
    unzip -q -o "${archive}" "${OMNI_OS_TAG}/OmniStream_Default/*" -d "${stage}" || {
        log_message "ERROR: could not extract ${OMNI_OS_TAG}/OmniStream_Default from ${archive}"
        return 30
    }
    mv -f "${stage}/${OMNI_OS_TAG}/OmniStream_Default" "${OMNI_DIR}" || return 30
    rm -rf "${stage}"
    chmod -R u+rwX,go+rX "${OMNI_DIR}" || return 30
}

omnistream_extract_dependencies() {
    local archive="$1" stage
    stage="${PERF_WORK_DIR}/omnistream-deps-stage"
    rm -rf "${stage}" "${OMNI_DEPS_DIR}"
    mkdir -p "${stage}" || return 30
    unzip -q -o "${archive}" "${OMNI_OS_TAG}/Dependency_library_Default/*" -d "${stage}" || {
        log_message "ERROR: could not extract ${OMNI_OS_TAG}/Dependency_library_Default from ${archive}"
        return 30
    }
    mv -f "${stage}/${OMNI_OS_TAG}/Dependency_library_Default" "${OMNI_DEPS_DIR}" || return 30
    rm -rf "${stage}"
    chmod -R u+rwX,go+rX "${OMNI_DEPS_DIR}" || return 30
}

# 发布包身份校验：版本号必须等于 1.4.0/26.2.RC1，Native 库必须是 aarch64 ELF，
# adaptor jar 必须包含 TNELLibrary 与被打补丁的 TaskManagerRunner，避免拿到
# 22.03/JDK17 变体或残缺包后在集群上才报 UnsatisfiedLinkError。
omnistream_verify_package() {
    local archive="$1" version_file machine listing adaptor="${FLINK_HOME}/lib/${OMNI_DEPLOYED_JAR}"
    version_file="${PERF_WORK_DIR}/omnistream-version.txt"
    unzip -p "${archive}" version.txt > "${version_file}" 2>/dev/null || {
        log_message "ERROR: ${archive} has no version.txt"
        return 30
    }
    if ! grep -qx "Component Version: ${OMNI_VERSION}" "${version_file}" ||
       ! grep -qx "Product Version: ${OMNI_PRODUCT_VERSION}" "${version_file}"; then
        log_message "ERROR: unexpected OmniStream version metadata: $(tr '\n' ' ' < "${version_file}")"
        return 30
    fi
    machine="$(readelf -h "${OMNI_DIR}/${OMNI_DEPLOYED_LIB}" | sed -n 's/^ *Machine: *//p' | head -1)"
    if [[ "${machine}" != *AArch64* ]]; then
        log_message "ERROR: ${OMNI_DIR}/${OMNI_DEPLOYED_LIB} is not an aarch64 ELF (Machine: ${machine:-unknown})"
        return 30
    fi
    # 一次取完整 listing 再匹配：`unzip -l | grep -q` 在 pipefail 下会因为 grep
    # 提前退出触发 SIGPIPE，把完整的包误判成残缺包。
    listing="$(unzip -l "${adaptor}" 2>/dev/null)" || {
        log_message "ERROR: ${adaptor} is not a readable jar"
        return 30
    }
    if [[ "${listing}" != *'org/apache/flink/runtime/taskexecutor/TaskManagerRunner'* ||
          "${listing}" != *'com/huawei/omniruntime/flink/'* ]]; then
        log_message "ERROR: ${adaptor} does not look like an OmniStream adaptor jar"
        return 30
    fi
    log_message "OmniStream ${OMNI_PRODUCT_VERSION} / ${OMNI_VERSION} artifacts verified for aarch64"
}

# L2 自检：libtnel.so 的 DT_NEEDED（libjvm、libjawt、omniop-*、rocksdb、rdkafka、
# xxhash、boundscheck）必须在本次任务的私有目录或 JDK 里解析得到。
omnistream_verify_shared_libraries() {
    local output missing
    output="$(LD_LIBRARY_PATH="$(omnistream_library_path)" \
        ldd "${OMNI_DIR}/${OMNI_DEPLOYED_LIB}" 2>&1 || true)"
    if grep -q 'not a dynamic executable' <<< "${output}"; then
        log_message "ERROR: ${OMNI_DEPLOYED_LIB} is not a dynamic executable"
        return 30
    fi
    missing="$(grep 'not found' <<< "${output}" || true)"
    if [[ -n "${missing}" ]]; then
        log_message "ERROR: ${OMNI_DEPLOYED_LIB} has unresolved dependencies: ${missing//$'\n'/; }"
        return 30
    fi
    printf '%s\n' "${output}" > "${RESULTS_DIR}/omnistream-ldd.txt"
    log_message "all ${OMNI_DEPLOYED_LIB} shared libraries resolve inside the private directories"
}

# 补丁版 TaskManagerRunner 在 runTaskManagerProcessSecurely 里直接引用
# org.json.JSONObject，缺这两个 jar 时 TM 会在 native 初始化之后抛
# NoClassDefFoundError 并退出（0 槽位）。取包顺序与发布包一致：离线目录 →
# 本次任务目录 → Maven Central → 华为镜像，全部按 SHA-256 校验。
omnistream_fetch_runtime_jar() {
    local name="$1" checksum="$2" maven_path="$3" offline target base
    offline="${OMNI_OFFLINE_DIR}/${name}"
    target="${PERF_WORK_DIR}/${name}"
    if [[ -s "${offline}" ]]; then
        omnistream_verify_archive "${offline}" "${checksum}" "${name}" || return $?
        target="${offline}"
    else
        if [[ ! -s "${target}" ]]; then
            for base in "${OMNI_MAVEN_BASE_URLS[@]}"; do
                rm -f "${target}.part"
                log_message "downloading ${name} from ${base}"
                with_network_proxy curl -fL --retry 2 --connect-timeout 30 --max-time 600 \
                    -o "${target}.part" "${base}/${maven_path}" && break
                rm -f "${target}.part"
            done
            [[ -s "${target}.part" ]] || {
                log_message "ERROR: could not download ${name} for the Flink lib directory"
                return 30
            }
            mv -f "${target}.part" "${target}" || return 30
        fi
        omnistream_verify_archive "${target}" "${checksum}" "${name}" || return $?
    fi
    cp -f "${target}" "${FLINK_HOME}/lib/" || return 30
}

omnistream_install_runtime_jars() {
    omnistream_fetch_runtime_jar "${OMNI_JSON_JAR}" "${OMNI_JSON_SHA256}" "${OMNI_JSON_MAVEN_PATH}" || return $?
    omnistream_fetch_runtime_jar "${OMNI_GSON_JAR}" "${OMNI_GSON_SHA256}" "${OMNI_GSON_MAVEN_PATH}" || return $?
    log_message "installed the json/gson jars required by the patched TaskManagerRunner"
}

# 发布包的文件名在版本间变过两次：1.1.0~1.4.0 早期是
# `boostkit-omniadaptor-flink-${ver}.jar` + `libboostkit-omnistream.so.${ver}`，
# 26.2.RC1（1.4.0）起是 `flink-tnel-*.jar` + `libtnel.so`，master 文档（1.5.0 口径）
# 又回到前者。这里按实际内容识别，不写死名字。
omnistream_deploy_adaptor() {
    local jar
    mkdir -p "${FLINK_HOME}/lib" || return 30
    OMNI_DEPLOYED_LIB="$(omnistream_first_existing \
        "${OMNI_DIR}/libtnel.so" \
        "${OMNI_DIR}"/libboostkit-omnistream.so.[0-9]* \
        "${OMNI_DIR}/libboostkit-omnistream.so")"
    jar="$(omnistream_first_existing \
        "${OMNI_DIR}"/flink-tnel-*.jar \
        "${OMNI_DIR}"/boostkit-omniadaptor-flink-*.jar)"
    [[ -n "${OMNI_DEPLOYED_LIB}" && -n "${jar}" ]] || {
        log_message "ERROR: ${OMNI_DIR} has no native library/adaptor jar for OmniStream ${OMNI_VERSION}"
        return 40
    }
    cp -f "${jar}" "${FLINK_HOME}/lib/" || return 30
    OMNI_DEPLOYED_LIB="$(basename "${OMNI_DEPLOYED_LIB}")"
    OMNI_DEPLOYED_JAR="$(basename "${jar}")"
    OMNI_NATIVE_SOURCE=release
    log_message "deployed ${OMNI_DEPLOYED_JAR} into ${FLINK_HOME}/lib, native library ${OMNI_DEPLOYED_LIB}"
}

omnistream_first_existing() {
    local candidate
    for candidate in "$@"; do
        [[ -e "${candidate}" ]] && { printf '%s\n' "${candidate}"; return 0; }
    done
    return 0
}

# 若离线目录里预置了自建原生产物，就用它覆盖发布包的 .so 与 adaptor：
# 规划器的支持表编译在 Java 侧，改配置绕不过去，只能换构建。
omnistream_deploy_prebuilt_native() {
    local dir="${OMNI_PREBUILT_DIR}" lib jar
    if [[ ! -d "${dir}" ]]; then
        log_message "no prebuilt native artifacts at ${dir}; using the release package"
        return 0
    fi
    # 不能直接用 `ls 通配符`：某个通配不匹配时 ls 退出码非 0，配合 set -e 会静默中断。
    # 自建 master 产物通常叫 libboostkit-omnistream.so.1.4.0 +
    # boostkit-omniadaptor-flink-1.4.0.jar；发布包仍是 libtnel.so + flink-tnel-*.jar。
    # 优先自建命名，避免预置目录里同时存在旧的 libtnel.so 时选到过期库。
    lib="$(omnistream_first_existing \
        "${dir}"/libboostkit-omnistream.so.[0-9]* \
        "${dir}"/libboostkit-omnistream.so \
        "${dir}/libtnel.so")"
    jar="$(omnistream_first_existing \
        "${dir}"/boostkit-omniadaptor-flink-*.jar \
        "${dir}"/flink-tnel-*.jar)"
    [[ -n "${lib}" && -n "${jar}" ]] || {
        log_message "ERROR: ${dir} must contain a native library and an adaptor jar"
        return 40
    }
    if [[ -s "${dir}/SHA256SUMS" ]]; then
        ( cd "${dir}" && sha256sum -c SHA256SUMS ) || {
            log_message "ERROR: prebuilt native artifacts in ${dir} failed SHA256SUMS"
            return 40
        }
    fi
    cp -f "${lib}" "${OMNI_DIR}/" || return 40
    # 可选：预置目录里同时放了与自建 .so 匹配的 omniop/boundscheck 等运行库时，
    # 一并覆盖发布包里的同名文件，避免自建 lib 链接到发布包的旧 ABI。
    for extra in "${dir}"/lib*.so*; do
        [[ -e "${extra}" ]] || continue
        cp -f "${extra}" "${OMNI_DIR}/" || return 40
    done
    cp -f "${jar}" "${FLINK_HOME}/lib/" || return 40
    OMNI_DEPLOYED_LIB="$(basename "${lib}")"
    OMNI_DEPLOYED_JAR="$(basename "${jar}")"
    OMNI_NATIVE_SOURCE=prebuilt
    omnistream_link_native_library_names || return $?
    log_message "using prebuilt OmniStream native artifacts: ${OMNI_DEPLOYED_LIB} + ${OMNI_DEPLOYED_JAR}"
}

# TNELLibrary 用 System.loadLibrary 名字（boostkit-omnistream / tnel）加载 JNI 库，
# 而自建产物文件名带版本号。只拷 libboostkit-omnistream.so.1.4.0 时 java.library.path
# 里找不到 libboostkit-omnistream.so，TM 会静默回退；这里补兼容软链。
omnistream_link_native_library_names() {
    local lib="${OMNI_DIR}/${OMNI_DEPLOYED_LIB}"
    [[ -e "${lib}" ]] || {
        log_message "ERROR: deployed native library is missing: ${lib}"
        return 40
    }
    if [[ "${OMNI_DEPLOYED_LIB}" == libboostkit-omnistream.so.* ]]; then
        ln -sfn "${OMNI_DEPLOYED_LIB}" "${OMNI_DIR}/libboostkit-omnistream.so" || return 40
    fi
    if [[ "${OMNI_DEPLOYED_LIB}" != "libtnel.so" ]]; then
        # 旧 adaptor 的 TNELLibrary 仍可能 loadLibrary("tnel")。
        ln -sfn "${OMNI_DEPLOYED_LIB}" "${OMNI_DIR}/libtnel.so" || return 40
    fi
}

# 基础版的 configure_flink 已经写出共享的集群参数；调优版只追加两处 native 加载
# 配置，并把 mini-batch 关掉（发行包默认值会让计划插入 MiniBatchAssigner，
# 使 Calc 链必回退，见 OmniStream 部署指南 5.3）。
omnistream_enable_planner_evidence_logging() {
    local conf
    for conf in "${FLINK_HOME}/conf/log4j.properties" \
                "${FLINK_HOME}/conf/log4j-cli.properties" \
                "${FLINK_HOME}/conf/log4j-session.properties"; do
        [[ -f "${conf}" ]] || continue
        grep -q 'logger.omnistream_graph.name' "${conf}" && continue
        cat >> "${conf}" <<'EOF'

# OmniStream: keep the per-operator native suitability decisions visible.
logger.omnistream_graph.name = com.huawei.omniruntime.flink.streaming.api.graph
logger.omnistream_graph.level = DEBUG
EOF
    done
    log_message 'enabled DEBUG logging for the OmniStream planner decisions'
}

# 只把 adaptor 放进 $FLINK_HOME/lib 不够：flink-table-planner-loader 会先于
# flink-tnel 被加载，规划器仍是 stock，Source: datagen / 结果表被判 NOT SUITABLE
# （release 包实测 0/23）。这里给 Flink 自带的 bin/config.sh 注入与测试机相同的
# PATCH 前置逻辑，配合 NATIVE_TNEL_ENABLE=1 让 adaptor 排到所有 lib 之前。
omnistream_patch_classpath() {
    local config="${FLINK_HOME}/bin/config.sh" adaptor="${FLINK_HOME}/lib/${OMNI_DEPLOYED_JAR}"
    [[ -f "${config}" ]] || {
        log_message "ERROR: Flink config.sh is missing: ${config}"
        return 30
    }
    [[ -s "${adaptor}" ]] || {
        log_message "ERROR: adaptor jar is missing before classpath patch: ${adaptor}"
        return 30
    }
    python3 - "${config}" "${adaptor}" <<'PY' || return 30
import re
import sys
from pathlib import Path

path, adaptor = sys.argv[1:3]
text = Path(path).read_text(encoding="utf-8")
if "NATIVE_TNEL_ENABLE" in text:
    # 已注入过：只更新 PATCH 路径，保证重建后指向本次任务的私有 adaptor。
    pattern = re.compile(r"(?m)^([ \t]*)PATCH=.*$")
    new_text, count = pattern.subn(
        lambda match: f'{match.group(1)}PATCH="{adaptor}"', text, count=1
    )
else:
    block = (
        f'    PATCH="{adaptor}"\n'
        '    if [[ "${NATIVE_TNEL_ENABLE:-0}" == "1" ]]; then\n'
        '        echo "$PATCH":"$FLINK_CLASSPATH""$FLINK_DIST"\n'
        '    else\n'
        '        echo "$FLINK_CLASSPATH""$FLINK_DIST"\n'
        '    fi'
    )
    pattern = re.compile(
        r'(?m)^([ \t]*)echo "\$FLINK_CLASSPATH""\$FLINK_DIST"\s*$'
    )
    new_text, count = pattern.subn(lambda match: block, text, count=1)
if count != 1:
    raise SystemExit(f"cannot find the constructFlinkClassPath echo anchor in {path}")
Path(path).write_text(new_text, encoding="utf-8")
PY
    grep -q 'NATIVE_TNEL_ENABLE' "${config}" || {
        log_message "ERROR: failed to inject NATIVE_TNEL_ENABLE into ${config}"
        return 30
    }
    grep -Fq "PATCH=\"${adaptor}\"" "${config}" || {
        log_message "ERROR: failed to point config.sh PATCH at ${adaptor}"
        return 30
    }
    log_message "patched ${config} to prepend ${OMNI_DEPLOYED_JAR} when NATIVE_TNEL_ENABLE=1"
}

omnistream_configure_flink() {
    local conf="${FLINK_HOME}/conf/flink-conf.yaml"
    configure_flink || return $?
    # checkpoint 要关：开着 checkpoint 时，补丁版 StreamingJobGraphGenerator 会对
    # “没有受支持状态算子（StreamGroupedReduceOperator / KeyedCoProcessOperator）”
    # 的作业整体回退，q0/q1/q2 这类无状态查询因此永远无法 native。
    # 注意不能写 interval: 0 —— Flink 的 CheckpointConfig 要求间隔 >= 10ms，
    # 0 会让 sql-client 启动即抛 IllegalArgumentException。关闭只能删键。
    sed -i -e 's/^table\.exec\.mini-batch\.enabled:.*/table.exec.mini-batch.enabled: false/' \
        -e '/^execution\.checkpointing\.interval:/d' \
        -e '/^execution\.checkpointing\.mode:/d' \
        -e '/^execution\.checkpointing\.checkpoints-after-tasks-finish\.enabled:/d' "${conf}" || return 30
    cat >> "${conf}" <<EOF
env.java.opts: -Djava.library.path=${OMNI_DIR}:${OMNI_DEPS_DIR}
omni.taskmanager.binaryfiles: ${OMNI_DIR}/${OMNI_DEPLOYED_LIB}
EOF
    grep -q '^execution.checkpointing.interval:' "${conf}" && {
        log_message "ERROR: checkpointing must be disabled (key removed) in ${conf}"
        return 30
    }
    grep -q "^omni.taskmanager.binaryfiles: ${OMNI_DIR}/${OMNI_DEPLOYED_LIB}$" "${conf}" || {
        log_message "ERROR: could not write the OmniStream load configuration into ${conf}"
        return 30
    }
    log_message "configured native loading: java.library.path=${OMNI_DIR}, binaryfiles=${OMNI_DIR}/${OMNI_DEPLOYED_LIB}"
}

omnistream_write_build_variant() {
    python3 - "${RESULTS_DIR}/build_variant.json" "${OMNI_DIR}" "${OMNI_DEPS_DIR}" \
        "${FLINK_HOME}" "${OMNI_DEPLOYED_LIB}" "${OMNI_DEPLOYED_JAR}" \
        "${OMNI_NATIVE_SOURCE:-release}" "${OMNI_PREBUILT_DIR}" \
        "${PERF_WORK_DIR}/omnistream-version.txt" "${EXPECTED_ARCH}" \
        "${OMNI_KNOWN_FALLBACK_QUERIES}" <<'PY'
import hashlib
import json
import re
import sys
from pathlib import Path

(
    output,
    omni_dir,
    deps_dir,
    flink_home,
    deployed_lib,
    deployed_jar,
    native_source,
    prebuilt_dir,
    version_file,
    arch,
    fallbacks,
) = sys.argv[1:12]


def digest(path: Path) -> str:
    hasher = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1 << 20), b""):
            hasher.update(chunk)
    return hasher.hexdigest()


omni_dir = Path(omni_dir)
deps_dir = Path(deps_dir)
flink_home = Path(flink_home)
version_text = Path(version_file).read_text(encoding="utf-8")
lib_path = omni_dir / deployed_lib
jar_path = flink_home / "lib" / deployed_jar
fallback_queries = [q for q in re.split(r"[,\s]+", fallbacks) if q]
payload = {
    "variant": "optimized",
    "parameters": {"variant": "optimized"},
    "provenance": {
        "component": "OmniStream (Kunpeng BoostKit)",
        "release_tag": "tag_BoostKit_26.2.RC1.B024",
        "release_url": "https://gitcode.com/openeuler/OmniStream/releases/download/tag_BoostKit_26.2.RC1.B024",
        "component_version": "1.4.0",
        "product_version": "26.2.RC1",
        "package": "BoostKit-omniruntime-omnistream-1.4.0.zip",
        "package_sha256": "09e695f047ba6174ff7e0dec06d7b5106eb23c4e0d9edbfea5afad98f34dea55",
        "dependency_package": "Dependency_library_OmniStream.zip",
        "dependency_package_sha256": "960a7c6fb392a9d24b80cb095c7b15eb4a9a3cf1011ee53eece4c5be5fd58092",
        "os_variant": "openEuler24.03_JDK8",
        "native_source": native_source,
        "prebuilt_dir": prebuilt_dir if native_source == "prebuilt" else "",
        "deployed_library": deployed_lib,
        "deployed_adaptor": deployed_jar,
        "architecture": arch,
        "known_fallback_queries": fallback_queries,
        "version_metadata": [line for line in version_text.splitlines() if line.strip()],
        "native_library": {
            "path": str(lib_path),
            "sha256": digest(lib_path),
        },
        "adaptor_jar": {
            "path": str(jar_path),
            "sha256": digest(jar_path),
        },
        "dependency_libraries": sorted(path.name for path in deps_dir.iterdir() if path.is_file()),
        "flink_runtime_jars": [
            {
                "name": "json-20240303.jar",
                "sha256": "3cf6cd6892e32e2b4c1c39e0f52f5248a2f5b37646fdfbb79a66b46b618414ed",
            },
            {
                "name": "gson-2.11.0.jar",
                "sha256": "57928d6e5a6edeb2abd3770a8f95ba44dce45f3b23b7a9dc2b309c581552a78b",
            },
        ],
        "activation": {
            "flink_conf": [
                "env.java.opts: -Djava.library.path=<private omnistream dir>:<private dependency dir>",
                f"omni.taskmanager.binaryfiles: <private omnistream dir>/{deployed_lib}",
                "table.exec.mini-batch.enabled: false",
                "execution.checkpointing.*: removed (checkpointing disabled)",
                "bin/config.sh: PATCH=<private adaptor> prepended when NATIVE_TNEL_ENABLE=1",
            ],
            "environment": [
                "OMNI_HOME=<private dependency dir>",
                "FLINK_PERFORMANCE=false",
                "NATIVE_TNEL_ENABLE=1",
                "WRITE_TO_FILE=TRUE",
            ],
            "probes": [
                f"readelf reports an AArch64 ELF for {deployed_lib}",
                f"ldd resolves every {deployed_lib} dependency inside the private directories",
                "TaskManager log must contain 'Loading Task Native Execution Library' during start",
                "TaskManager log must contain 'welcome to native' or 'useOmniFlag is true' during test",
                "native evidence must cover every Nexmark query except known_fallback_queries",
            ],
        },
    },
}
Path(output).write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
PY
    [[ -s "${RESULTS_DIR}/build_variant.json" ]] || {
        log_message "ERROR: could not write ${RESULTS_DIR}/build_variant.json"
        return 30
    }
    log_message "wrote ${RESULTS_DIR}/build_variant.json with the OmniStream provenance"
}

# Runner 上如果已经有 OmniStream 源码构建树（/opt/buildtools），自动把当前的
# libboostkit-omnistream.so 与 adaptor 整理成预置目录，省掉手工 cp。没有构建树时
# 什么也不做，交给 OMNI_REQUIRE_PREBUILT 的早期失败给出明确提示。
omnistream_stage_prebuilt_from_build_tree() {
    local root="${OMNI_NATIVE_BUILD_DIR}" lib jar extra
    [[ -d "${OMNI_PREBUILT_DIR}" ]] && return 0
    [[ -d "${root}" ]] || return 0
    lib="$(omnistream_first_existing \
        "${root}"/lib/libboostkit-omnistream.so.[0-9]* \
        "${root}"/OmniStream/cpp/build/jni/libboostkit-omnistream.so.[0-9]* \
        "${root}/lib/libtnel.so")"
    jar="$(omnistream_first_existing \
        "${root}"/OmniAdaptor/omnistream/omniop-flink-extension/java/target/boostkit-omniadaptor-flink-*.jar \
        "${root}"/OmniAdaptor/omnistream/omniop-flink-extension/java/target/flink-tnel-*.jar)"
    [[ -n "${lib}" && -n "${jar}" ]] || return 0
    mkdir -p "${OMNI_PREBUILT_DIR}" || return 40
    cp -f "${lib}" "${OMNI_PREBUILT_DIR}/" || return 40
    cp -f "${jar}" "${OMNI_PREBUILT_DIR}/" || return 40
    for extra in "${root}"/lib/libboostkit-omniop-*.so "${root}/lib/libboundscheck.so"; do
        [[ -e "${extra}" ]] || continue
        cp -f "${extra}" "${OMNI_PREBUILT_DIR}/" || return 40
    done
    log_message "staged prebuilt native artifacts from ${root} into ${OMNI_PREBUILT_DIR}"
}

# The OmniStream 1.4.0 release ships aarch64 artifacts only.  On x86_64 the
# optimized leg builds the same Apache Flink 1.16.3 release the base variant
# uses and records that no native tuning is in effect.
flink_optimized_write_stock_variant() {
    mkdir -p "${RESULTS_DIR}" || return 30
    python3 - "${RESULTS_DIR}/build_variant.json" "${EXPECTED_ARCH}" \
        "${SOFTWARE_VERSION}" "${PERF_RUN_ID}" <<'PY'
import json
import sys
from pathlib import Path

output, architecture, version, run_id = sys.argv[1:5]
payload = {
    "variant": "optimized",
    "software": "flink",
    "version": version,
    "architecture": architecture,
    "run_id": run_id,
    "source": {"mode": "upstream-stock"},
    "optimization": {
        "kind": "none-on-this-architecture",
        "tuned_paths_effective": False,
        "reason": (
            "OmniStream 1.4.0 publishes aarch64 JNI/OmniOperator artifacts only; "
            "x86_64 builds and runs the stock Apache Flink distribution"
        ),
    },
    "parameters": {"variant": "optimized", "engine": "jvm", "omnistream": False},
}
Path(output).write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
PY
    log_message "recorded build variant: optimized (upstream stock Flink, native tuning not in effect)"
}

build_flink_optimized() {
    local package deps
    initialize_runtime || return $?
    if ! flink_optimized_native_enabled; then
        log_message "NOTICE: OmniStream ${OMNI_VERSION} publishes aarch64 artifacts only" \
            "(EXPECTED_ARCH=${EXPECTED_ARCH}); building the stock Apache Flink ${SOFTWARE_VERSION} distribution for this run"
        build_flink_base || return $?
        flink_optimized_write_stock_variant || return $?
        return 0
    fi
    omnistream_require_architecture || return $?
    if [[ "${OMNI_REQUIRE_PREBUILT}" == "1" ]]; then
        omnistream_stage_prebuilt_from_build_tree || return $?
    fi
    if [[ "${OMNI_REQUIRE_PREBUILT}" == "1" && ! -d "${OMNI_PREBUILT_DIR}" ]]; then
        log_message "ERROR: prebuilt native artifacts were requested (OMNI_REQUIRE_PREBUILT=1) but" \
            "${OMNI_PREBUILT_DIR} does not exist. Put libboostkit-omnistream.so*/libtnel.so and" \
            "boostkit-omniadaptor-flink-*.jar/flink-tnel-*.jar there, point OMNI_NATIVE_BUILD_DIR" \
            "at an existing OmniStream build tree, or leave OMNI_REQUIRE_PREBUILT unset to use the" \
            "pinned release package."
        return 30
    fi
    install_build_dependencies || return $?
    omnistream_ensure_verification_tools || return $?
    prepare_bisheng_jdk || return $?
    prepare_flink_release || return $?
    prepare_nexmark || return $?
    omnistream_locate_archive "${OMNI_PACKAGE_NAME}" "${OMNI_PACKAGE_SHA256}" || return $?
    package="${OMNI_ARCHIVE_PATH}"
    omnistream_locate_archive "${OMNI_DEPS_NAME}" "${OMNI_DEPS_SHA256}" || return $?
    deps="${OMNI_ARCHIVE_PATH}"
    omnistream_extract_release "${package}" || return $?
    omnistream_extract_dependencies "${deps}" || return $?
    omnistream_deploy_adaptor || return $?
    omnistream_link_native_library_names || return $?
    if [[ "${OMNI_REQUIRE_PREBUILT}" == "1" ]]; then
        omnistream_deploy_prebuilt_native || return $?
        omnistream_link_native_library_names || return $?
    fi
    omnistream_patch_classpath || return $?
    omnistream_write_deployment || return $?
    omnistream_install_runtime_jars || return $?
    omnistream_verify_package "${package}" || return $?
    omnistream_verify_shared_libraries || return $?
    omnistream_enable_planner_evidence_logging || return $?
    omnistream_configure_flink || return $?
    omnistream_write_build_variant || return $?
}
