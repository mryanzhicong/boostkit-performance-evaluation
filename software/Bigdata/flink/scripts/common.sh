#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CASE_DIR="${SCRIPT_DIR}"
SOFTWARE_VERSION="${SOFTWARE_VERSION:-1.16.3}"
PERF_VARIANT="${PERF_VARIANT:-base}"
EXPECTED_ARCH="${EXPECTED_ARCH:-$(uname -m)}"
PERF_RUN_ID="${PERF_RUN_ID:-}"
PERF_WORK_DIR="${PERF_WORK_DIR:-}"
RESULTS_DIR="${RESULTS_DIR:-}"
PERF_ACTUAL_VERSION_FILE="${PERF_ACTUAL_VERSION_FILE:-}"
STANDALONE_OWNS_WORK_DIR="${STANDALONE_OWNS_WORK_DIR:-0}"
STANDALONE_KEEP_WORK_DIR="${STANDALONE_KEEP_WORK_DIR:-0}"

FLINK_RELEASE="flink-${SOFTWARE_VERSION}-bin-scala_2.12.tgz"
FLINK_SHA512="12c4333b3589bfe0ba9e2c394c1f71683d932c7733deba12d08dbf9cff6d4fd1cb3a3d08177b2382bccf6287637a224fb7ed0e612502a37efcd4b5520c275082"
BISHENG_JDK_RELEASE="8u472-b11"
BISHENG_JDK_BASE_URL="https://repo.huaweicloud.com/kunpeng/archive/compiler/bisheng_jdk"
BISHENG_JDK_OFFLINE_DIR="${BISHENG_JDK_OFFLINE_DIR:-/home/runner/software/bishengjdk}"
NEXMARK_REPOSITORY="https://github.com/nexmark/nexmark.git"
NEXMARK_REVISION="6b3646c3baec701f1fa74baf938d235f742e5d3c"
FLINK_ARCHIVE_DIR="${FLINK_ARCHIVE_DIR:-/home/runner/software/flink}"

# OmniStream (Kunpeng BoostKit) 1.4.0 release used by the optimized variant.
# Every archive is pinned to the release asset of
# tag_BoostKit_26.2.RC1.B024 published at gitcode.com/openeuler/OmniStream.
OMNI_VERSION="1.4.0"
OMNI_PRODUCT_VERSION="26.2.RC1"
OMNI_RELEASE_TAG="tag_BoostKit_26.2.RC1.B024"
OMNI_BASE_URL="https://gitcode.com/openeuler/OmniStream/releases/download/${OMNI_RELEASE_TAG}"
OMNI_OS_TAG="openEuler24.03_JDK8"
OMNI_PACKAGE_NAME="BoostKit-omniruntime-omnistream-${OMNI_VERSION}.zip"
OMNI_PACKAGE_SHA256="09e695f047ba6174ff7e0dec06d7b5106eb23c4e0d9edbfea5afad98f34dea55"
OMNI_DEPS_NAME="Dependency_library_OmniStream.zip"
OMNI_DEPS_SHA256="960a7c6fb392a9d24b80cb095c7b15eb4a9a3cf1011ee53eece4c5be5fd58092"
OMNI_OFFLINE_DIR="${OMNI_OFFLINE_DIR:-/home/runner/software/flink}"
# 可选的自建原生产物预置目录（默认不使用）。release 1.4.0 配合
# NATIVE_TNEL_ENABLE=1 + config.sh PATCH 前置 adaptor 即可让除 q10/q12 外的
# 21 条 native；只有需要换用源码 HEAD 构建的 impl 时才设置
# OMNI_REQUIRE_PREBUILT=1 并提供本目录。目录里放：
#   libboostkit-omnistream.so* | libtnel.so          （二者之一，优先前者）
#   boostkit-omniadaptor-flink-*.jar | flink-tnel-*.jar（二者之一，优先前者）
#   SHA256SUMS（可选，存在则逐个校验）
OMNI_PREBUILT_DIR="${OMNI_PREBUILT_DIR:-${OMNI_OFFLINE_DIR}/omnistream-native-${OMNI_VERSION}-aarch64}"
# 默认 0：直接用 pinned release 包；构建阶段会把 adaptor 前置到 config.sh 的
# classpath（NATIVE_TNEL_ENABLE=1），release 1.4.0 实测 21/23 native。
# 需要自建 prebuilt 产物时显式设置 OMNI_REQUIRE_PREBUILT=1。
OMNI_REQUIRE_PREBUILT="${OMNI_REQUIRE_PREBUILT:-0}"
# 当前自建 master 产物仍无法 native 的查询（不是使能失败）：
#   q10: filesystem sink 链把 datagen source 送进 DataStream 校验，只认 KafkaSource；
#   q12: processing-time TUMBLE 窗口，WindowAggregate 只支持 event time。
# 这两条允许回退；其余 21 条必须 native。名单可由环境变量覆盖。
OMNI_KNOWN_FALLBACK_QUERIES="${OMNI_KNOWN_FALLBACK_QUERIES:-q10 q12}"
# 可选：Runner 上存在 OmniStream 源码构建树时，构建阶段自动把当前产物整理到
# OMNI_PREBUILT_DIR，避免再手工拷贝；目录不存在时保持原样。
OMNI_NATIVE_BUILD_DIR="${OMNI_NATIVE_BUILD_DIR:-/opt/buildtools}"
export OMNI_REQUIRE_PREBUILT OMNI_KNOWN_FALLBACK_QUERIES OMNI_NATIVE_BUILD_DIR
OMNI_DEPLOYMENT_FILE_NAME="omnistream-deployment.env"
OMNI_LIBRARY="libtnel.so"
OMNI_ADAPTOR_JAR="flink-tnel-0.1-SNAPSHOT.jar"
OMNI_NATIVE_LOAD_MARKER="Loading Task Native Execution Library"
OMNI_NATIVE_RUN_MARKER="welcome to native"
OMNI_TASK_FLAG_MARKER="useOmniFlag is"
# 打过补丁的 TaskManagerRunner 依赖 org.json 与 gson（部署指南「安装必要依赖」要求
# 补进 $FLINK_HOME/lib）。SHA-256 取自官方发布产物，sha1 与 Maven Central /
# 华为镜像发布的 .sha1 逐位一致。
OMNI_JSON_JAR="json-20240303.jar"
OMNI_JSON_SHA256="3cf6cd6892e32e2b4c1c39e0f52f5248a2f5b37646fdfbb79a66b46b618414ed"
OMNI_JSON_MAVEN_PATH="org/json/json/20240303/json-20240303.jar"
OMNI_GSON_JAR="gson-2.11.0.jar"
OMNI_GSON_SHA256="57928d6e5a6edeb2abd3770a8f95ba44dce45f3b23b7a9dc2b309c581552a78b"
OMNI_GSON_MAVEN_PATH="com/google/code/gson/gson/2.11.0/gson-2.11.0.jar"
OMNI_MAVEN_BASE_URLS=(
    "https://repo.maven.apache.org/maven2"
    "https://repo.huaweicloud.com/repository/maven"
)

log_message() { printf '[flink] [%s] %s\n' "$(TZ=UTC-8 date '+%F %T')" "$*"; }

validate_variant() {
    case "${PERF_VARIANT}" in
        base|optimized) ;;
        *) log_message "ERROR: invalid build variant: ${PERF_VARIANT}"; return 10 ;;
    esac
}

configure_runtime_paths() {
    validate_variant || return $?
    [[ "${SOFTWARE_VERSION}" == 1.16.3 ]] || { log_message "ERROR: unsupported Flink version: ${SOFTWARE_VERSION}"; return 10; }
    [[ "${EXPECTED_ARCH}" == "$(uname -m)" ]] || { log_message "ERROR: runner architecture differs from ${EXPECTED_ARCH}"; return 20; }
    if [[ -z "${PERF_RUN_ID}" ]]; then
        PERF_RUN_ID="local-$(date -u '+%Y%m%dT%H%M%SZ')-$$"
    fi
    [[ "${PERF_RUN_ID}" =~ ^[A-Za-z0-9._-]+$ ]] || { log_message 'ERROR: unsafe run ID'; return 10; }
    if [[ -z "${PERF_WORK_DIR}" ]]; then
        PERF_WORK_DIR="/home/runner/boostkit-perf/flink/local-${PERF_RUN_ID}"
        STANDALONE_OWNS_WORK_DIR=1
    fi
    if [[ -z "${RESULTS_DIR}" ]]; then
        if [[ "${PERF_VARIANT}" == optimized ]]; then
            RESULTS_DIR="${CASE_DIR}/results/${SOFTWARE_VERSION}/optimized/${PERF_RUN_ID}"
        else
            RESULTS_DIR="${CASE_DIR}/results/${SOFTWARE_VERSION}/${PERF_RUN_ID}"
        fi
    elif [[ "${RESULTS_DIR}" != /* ]]; then
        RESULTS_DIR="$(pwd -P)/${RESULTS_DIR}"
    fi
    PERF_ACTUAL_VERSION_FILE="${PERF_ACTUAL_VERSION_FILE:-${RESULTS_DIR}/actual-version.txt}"
    TMPDIR="${PERF_WORK_DIR}/tmp"
    FLINK_HOME="${PERF_WORK_DIR}/flink-${SOFTWARE_VERSION}"
    NEXMARK_SOURCE="${PERF_WORK_DIR}/nexmark-source"
    NEXMARK_HOME="${PERF_WORK_DIR}/nexmark"
    FLINK_DATA="${PERF_WORK_DIR}/data"
    OMNI_DIR="${PERF_WORK_DIR}/omnistream"
    OMNI_DEPS_DIR="${PERF_WORK_DIR}/omnistream-deps"
    FLINK_PID_DIR="${PERF_WORK_DIR}/pids/main"
    FLINK_REST_PORT="$((20000 + $(printf '%s' "${PERF_RUN_ID}" | cksum | cut -d ' ' -f 1) % 20000))"
    FLINK_RPC_PORT="$((FLINK_REST_PORT + 1))"
    NEXMARK_METRIC_PORT="$((FLINK_REST_PORT + 2))"
    export SOFTWARE_VERSION PERF_VARIANT EXPECTED_ARCH PERF_RUN_ID PERF_WORK_DIR RESULTS_DIR
    export PERF_ACTUAL_VERSION_FILE TMPDIR FLINK_HOME FLINK_PID_DIR NEXMARK_HOME
    export OMNI_DIR OMNI_DEPS_DIR
}

initialize_runtime() {
    configure_runtime_paths || return $?
    mkdir -p "${PERF_WORK_DIR}" "${RESULTS_DIR}" "${TMPDIR}" \
        "${FLINK_DATA}/tmp" "${FLINK_DATA}/rocksdb" "${FLINK_DATA}/checkpoint"
}

load_java() {
    local java_file="${PERF_WORK_DIR}/java-home.txt"
    [[ -s "${java_file}" ]] || { log_message "ERROR: JDK path is missing: ${java_file}"; return 40; }
    JAVA_HOME="$(< "${java_file}")"
    [[ -x "${JAVA_HOME}/bin/java" ]] || { log_message "ERROR: JDK is missing: ${JAVA_HOME}"; return 40; }
    PATH="${JAVA_HOME}/bin:${PATH}"
    export JAVA_HOME PATH
}

with_network_proxy() {
    if [[ -n "${PERF_PROXY:-}" ]]; then
        http_proxy="${PERF_PROXY}" https_proxy="${PERF_PROXY}" "$@"
    else
        "$@"
    fi
}

# libtnel.so 的 DT_NEEDED 含 libjvm.so / libjawt.so，而它们不在 JDK 顶层：JDK8 通
# 常在 jre/lib/<arch>/server 与 jre/lib/<arch>，JDK17 在 lib/server 与 lib。这里
# 既枚举常见目录，也按实际目录树找一遍 libjvm/libjawt，避免绑死某一套布局。
# build 阶段把实际部署的文件名写进 ${PERF_WORK_DIR}/omnistream-deployment.env，
# start/test 阶段读回来：发布包与自建产物的 .so / jar 命名不同，不能写死。
omnistream_load_deployment() {
    local file="${PERF_WORK_DIR}/${OMNI_DEPLOYMENT_FILE_NAME}"
    # 只在尚未由构建函数赋值时回退到发布包命名：调用方刚部署完 prebuilt 产物时，
    # 不能被这里的默认值覆盖，否则 start/test 会去找不存在的 libtnel.so。
    OMNI_DEPLOYED_JAR="${OMNI_DEPLOYED_JAR:-${OMNI_ADAPTOR_JAR}}"
    OMNI_DEPLOYED_LIB="${OMNI_DEPLOYED_LIB:-${OMNI_LIBRARY}}"
    if [[ -s "${file}" ]]; then
        # shellcheck disable=SC1090
        source "${file}"
    fi
    export OMNI_DEPLOYED_JAR OMNI_DEPLOYED_LIB
}

omnistream_write_deployment() {
    local file="${PERF_WORK_DIR}/${OMNI_DEPLOYMENT_FILE_NAME}"
    mkdir -p "${PERF_WORK_DIR}" || return 40
    {
        printf 'OMNI_DEPLOYED_JAR=%q\n' "${OMNI_DEPLOYED_JAR:-${OMNI_ADAPTOR_JAR}}"
        printf 'OMNI_DEPLOYED_LIB=%q\n' "${OMNI_DEPLOYED_LIB:-${OMNI_LIBRARY}}"
        printf 'OMNI_NATIVE_SOURCE=%q\n' "${OMNI_NATIVE_SOURCE:-release}"
    } > "${file}" || return 40
    return 0
}

omnistream_library_path() {
    local path dir home="${JAVA_HOME:-}" library
    path="${OMNI_DIR}:${OMNI_DEPS_DIR}"
    if [[ -n "${home}" && -d "${home}" ]]; then
        for dir in "${home}/jre/lib/aarch64/server" "${home}/jre/lib/aarch64" \
                   "${home}/lib/server" "${home}/lib"; do
            [[ -d "${dir}" ]] || continue
            [[ ":${path}:" == *":${dir}:"* ]] || path="${path}:${dir}"
        done
        while IFS= read -r library; do
            dir="$(dirname "${library}")"
            [[ ":${path}:" == *":${dir}:"* ]] || path="${path}:${dir}"
        done < <(find "${home}" -maxdepth 5 -type f \
            \( -name 'libjvm.so' -o -name 'libjawt.so' \) 2>/dev/null)
    fi
    printf '%s' "${path}"
}

# Nexmark 的 CpuMetricSender 用 `jps` 找 TaskManagerRunner 进程，再按 PID 采集
# /proc/<pid>/stat 的 CPU。真实 `jps` 只反映同 task 的 hsperfdata 视图，在这个
# Runner 上返回空列表（TM 进程其实活着，stop 阶段还能正常按 pid 停掉），使
# sender 直接抛 "There is no Flink TaskManager is running."。这里放一个只列本任务
# 私有 pid 文件登记、且 cmdline 确实是 TaskManagerRunner 的 shim，让 sender 采到的
# 就是我们起的 TM，而不是全机 JVM。
prepare_nexmark_jps_shim() {
    local shim_dir="${PERF_WORK_DIR}/tools"
    mkdir -p "${shim_dir}" || return 40
    cat > "${shim_dir}/jps" <<'SHIM'
#!/usr/bin/env bash
# 只输出本任务登记过的 TaskManager 进程，格式与 jps 一致：<pid> TaskManagerRunner
shopt -s nullglob
for pid_file in "${FLINK_PID_DIR}"/*.pid "${PERF_WORK_DIR}"/pids/tm2/*.pid; do
    while IFS= read -r pid; do
        [[ "${pid}" =~ ^[0-9]+$ ]] || continue
        [[ -r "/proc/${pid}/cmdline" ]] || continue
        tr '\0' ' ' < "/proc/${pid}/cmdline" | grep -q 'org.apache.flink.runtime.taskexecutor.TaskManagerRunner' || continue
        printf '%s TaskManagerRunner\n' "${pid}"
    done < "${pid_file}"
done
SHIM
    chmod 755 "${shim_dir}/jps" || return 40
}

# sender 启动后必须真的开始在采 TM 的 CPU，否则后面每条查询的 Cores 指标都是空的。
wait_for_cpu_metric_sender() {
    local attempt log="${NEXMARK_HOME}/log/metric-client.log"
    for ((attempt = 1; attempt <= 20; attempt++)); do
        grep -q 'Start to monitor process' "${log}" 2>/dev/null && return 0
        sleep 1
    done
    log_message "ERROR: Nexmark CpuMetricSender did not start monitoring any TaskManager"
    log_message "---- jps shim output ----"
    PATH="${PERF_WORK_DIR}/tools:${PATH}" jps 2>&1 | sed 's/^/[flink-log] /' || true
    log_message "---- last 20 lines of metric-client.log ----"
    tail -n 20 "${log}" 2>/dev/null | sed 's/^/[flink-log] /' || true
    log_message "---- last 20 lines of metric-client-console.log ----"
    tail -n 20 "${NEXMARK_HOME}/log/metric-client-console.log" 2>/dev/null | sed 's/^/[flink-log] /' || true
    return 40
}

# 集群/进程起不来时把 JM、TM 日志尾部直接打进流水线日志：否则只能等 artifact
# 上传后才能看到 NoClassDefFoundError、native 初始化失败这类决定性证据。
dump_runtime_log_tails() {
    local log
    for log in "${FLINK_HOME}"/log/*.log; do
        [[ -f "${log}" ]] || continue
        log_message "---- last 30 lines of $(basename "${log}") ----"
        tail -n 30 "${log}" 2>/dev/null | sed 's/^/[flink-log] /' || true
    done
}

omnistream_task_logs() {
    local log
    for log in "${FLINK_HOME}"/log/*taskexecutor*.log "${FLINK_HOME}"/log/*taskmanager*.log; do
        [[ -f "${log}" ]] && printf '%s\n' "${log}"
    done
}

# The OmniStream native runtime exists for aarch64 only.  On x86_64 the
# optimized variant is an explicit upstream-stock fallback, so the native
# environment, adaptor checks and TM load probe must be skipped there.
flink_optimized_native_enabled() {
    [[ "${PERF_VARIANT}" == "optimized" && "${EXPECTED_ARCH}" == "aarch64" ]]
}

# TaskManager native 侧通过 getenv 读取这些变量，而 `flink run` 的客户端 JVM 会读
# FLINK_PERFORMANCE 决定算子支持表，因此 TM 和客户端必须看到同一份取值：两个阶段
# 各自在启动进程前调用本函数，从当前 shell 导出，而不是只写进 flink-conf.yaml。
export_omnistream_environment() {
    flink_optimized_native_enabled || return 0
    omnistream_load_deployment
    [[ -s "${OMNI_DIR}/${OMNI_DEPLOYED_LIB}" ]] || {
        log_message "ERROR: OmniStream native library is missing: ${OMNI_DIR}/${OMNI_DEPLOYED_LIB}"
        return 40
    }
    [[ -s "${FLINK_HOME}/lib/${OMNI_DEPLOYED_JAR}" ]] || {
        log_message "ERROR: OmniStream adaptor jar is missing: ${FLINK_HOME}/lib/${OMNI_DEPLOYED_JAR}"
        return 40
    }
    [[ -d "${OMNI_DEPS_DIR}" ]] || {
        log_message "ERROR: OmniStream dependency directory is missing: ${OMNI_DEPS_DIR}"
        return 40
    }
    OMNI_HOME="${OMNI_DEPS_DIR}"
    FLINK_PERFORMANCE=false
    # 关键：让 Flink 的 bin/config.sh 把 adaptor 前置到 classpath。只把 jar 放进
    # $FLINK_HOME/lib 不够——flink-table-planner-loader 会先于 flink-tnel 被加载，
    # 规划器仍是 stock，datagen/结果表会被判 NOT SUITABLE（release 包实测 0/23）。
    NATIVE_TNEL_ENABLE=1
    WRITE_TO_FILE=TRUE
    LD_LIBRARY_PATH="$(omnistream_library_path)${LD_LIBRARY_PATH:+:${LD_LIBRARY_PATH}}"
    export OMNI_HOME FLINK_PERFORMANCE NATIVE_TNEL_ENABLE WRITE_TO_FILE LD_LIBRARY_PATH
    log_message "OmniStream environment: OMNI_HOME=${OMNI_HOME} FLINK_PERFORMANCE=false" \
        "NATIVE_TNEL_ENABLE=1 WRITE_TO_FILE=TRUE"
}

# L3 自检：TM 进程启动后必须打出 adaptor jar 里的加载日志，否则说明
# flink-tnel jar 没有进 TM 的 classpath（或 TM 起不来），后续用例一定全回退。
omnistream_wait_for_tm_load() {
    local attempt log
    flink_optimized_native_enabled || return 0
    for ((attempt = 1; attempt <= 30; attempt++)); do
        while IFS= read -r log; do
            if grep -q "${OMNI_NATIVE_LOAD_MARKER}" "${log}" 2>/dev/null; then
                log_message "TaskManager loaded the OmniStream native library: $(basename "${log}")"
                return 0
            fi
        done < <(omnistream_task_logs)
        sleep 2
    done
    log_message "ERROR: no TaskManager log contains '${OMNI_NATIVE_LOAD_MARKER}' under ${FLINK_HOME}/log"
    return 40
}

