#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../common.sh"

write_hadoop_configs() {
    local conf="${HADOOP_HOME}/etc/hadoop" fqdn="127.0.0.1"
    mkdir -p "${conf}" || return 40
    cat > "${conf}/core-site.xml" <<XML
<?xml version="1.0"?>
<configuration>
  <property><name>fs.defaultFS</name><value>hdfs://${fqdn}:$(hdfs_port)</value></property>
  <property><name>hadoop.tmp.dir</name><value>${HIVE_RUNTIME_DIR}/hadoop-tmp</value></property>
  <property><name>ipc.client.connect.max.retries</name><value>100</value></property>
  <property><name>ipc.client.connect.retry.interval</name><value>10000</value></property>
  <property><name>hadoop.proxyuser.root.hosts</name><value>*</value></property>
  <property><name>hadoop.proxyuser.root.groups</name><value>*</value></property>
</configuration>
XML
    cat > "${conf}/hdfs-site.xml" <<XML
<?xml version="1.0"?>
<configuration>
  <property><name>dfs.replication</name><value>${HIVE_REPLICATION}</value></property>
  <property><name>dfs.namenode.name.dir</name><value>${HIVE_RUNTIME_DIR}/hdfs/nn</value></property>
  <property><name>dfs.datanode.data.dir</name><value>${HIVE_RUNTIME_DIR}/hdfs/dn1,${HIVE_RUNTIME_DIR}/hdfs/dn2,${HIVE_RUNTIME_DIR}/hdfs/dn3</value></property>
  <property><name>dfs.http.address</name><value>${fqdn}:$(nn_http_port)</value></property>
  <property><name>dfs.namenode.http-bind-host</name><value>0.0.0.0</value></property>
  <property><name>dfs.datanode.handler.count</name><value>600</value></property>
  <property><name>dfs.namenode.handler.count</name><value>600</value></property>
  <property><name>dfs.namenode.service.handler.count</name><value>600</value></property>
  <property><name>ipc.server.handler.queue.size</name><value>300</value></property>
  <property><name>dfs.webhdfs.enabled</name><value>true</value></property>
</configuration>
XML
    cat > "${conf}/yarn-site.xml" <<XML
<?xml version="1.0"?>
<configuration>
  <property><name>yarn.nodemanager.aux-services</name><value>mapreduce_shuffle</value></property>
  <property><name>yarn.resourcemanager.hostname</name><value>${fqdn}</value></property>
  <property><name>yarn.resourcemanager.bind-host</name><value>0.0.0.0</value></property>
  <property><name>yarn.resourcemanager.webapp.address</name><value>${fqdn}:$(yarn_port)</value></property>
  <property><name>yarn.nodemanager.resource.memory-mb</name><value>230000</value></property>
  <property><name>yarn.scheduler.maximum-allocation-mb</name><value>230000</value></property>
  <property><name>yarn.scheduler.minimum-allocation-mb</name><value>1024</value></property>
  <property><name>yarn.nodemanager.resource.cpu-vcores</name><value>64</value></property>
  <property><name>yarn.scheduler.maximum-allocation-vcores</name><value>64</value></property>
  <property><name>yarn.scheduler.minimum-allocation-vcores</name><value>1</value></property>
  <property><name>yarn.log-aggregation-enable</name><value>true</value></property>
  <property><name>yarn.client.nodemanager-connect.max-wait-ms</name><value>300000</value></property>
  <property><name>yarn.nodemanager.vmem-pmem-ratio</name><value>2.1</value></property>
  <property><name>yarn.nodemanager.vmem-check-enabled</name><value>false</value></property>
  <property><name>yarn.nodemanager.pmem-check-enabled</name><value>false</value></property>
  <property><name>yarn.nodemanager.local-dirs</name><value>${HIVE_RUNTIME_DIR}/yarn/local</value></property>
  <property><name>yarn.nodemanager.log-dirs</name><value>${HIVE_RUNTIME_DIR}/yarn/log</value></property>
  <property><name>yarn.timeline-service.enabled</name><value>true</value></property>
  <property><name>yarn.timeline-service.hostname</name><value>${fqdn}</value></property>
  <property><name>yarn.timeline-service.http-cross-origin.enabled</name><value>true</value></property>
  <property><name>yarn.resourcemanager.system-metrics-publisher.enabled</name><value>true</value></property>
  <property><name>yarn.application.classpath</name><value>${conf},${HADOOP_HOME}/share/hadoop/common/*,${HADOOP_HOME}/share/hadoop/common/lib/*,${HADOOP_HOME}/share/hadoop/hdfs/*,${HADOOP_HOME}/share/hadoop/hdfs/lib/*,${HADOOP_HOME}/share/hadoop/mapreduce/*,${HADOOP_HOME}/share/hadoop/mapreduce/lib/*,${HADOOP_HOME}/share/hadoop/yarn/*,${HADOOP_HOME}/share/hadoop/yarn/lib/*</value></property>
</configuration>
XML
    cat > "${conf}/mapred-site.xml" <<XML
<?xml version="1.0"?>
<configuration>
  <property><name>mapreduce.framework.name</name><value>yarn</value><final>true</final></property>
  <property><name>mapreduce.job.reduce.slowstart.completedmaps</name><value>0.88</value></property>
  <property><name>mapreduce.map.memory.mb</name><value>6144</value></property>
  <property><name>mapreduce.reduce.memory.mb</name><value>6144</value></property>
  <property><name>mapreduce.map.java.opts</name><value>-Xmx5530m</value></property>
  <property><name>mapreduce.reduce.java.opts</name><value>-Xmx2765m</value></property>
  <property><name>mapred.child.java.opts</name><value>-Xmx2048m -Xms2048m</value></property>
  <property><name>mapred.reduce.parallel.copies</name><value>20</value></property>
  <property><name>mapreduce.application.classpath</name><value>${conf},${HADOOP_HOME}/share/hadoop/common/*,${HADOOP_HOME}/share/hadoop/common/lib/*,${HADOOP_HOME}/share/hadoop/hdfs/*,${HADOOP_HOME}/share/hadoop/hdfs/lib/*,${HADOOP_HOME}/share/hadoop/mapreduce/*,${HADOOP_HOME}/share/hadoop/mapreduce/lib/*,${HADOOP_HOME}/share/hadoop/yarn/*,${HADOOP_HOME}/share/hadoop/yarn/lib/*</value></property>
</configuration>
XML
    printf '127.0.0.1\n' > "${conf}/workers"
    cat > "${conf}/hadoop-env.sh" <<ENV
export JAVA_HOME=${JAVA_HOME}
export HADOOP_HOME=${HADOOP_HOME}
export HADOOP_CONF_DIR=${conf}
export HADOOP_LOG_DIR=${HIVE_RUNTIME_DIR}/logs/hadoop
export HADOOP_PID_DIR=${HIVE_RUNTIME_DIR}/pids
export TEZ_CONF_DIR=${TEZ_HOME}/conf
export TEZ_JARS=${TEZ_HOME}
export HADOOP_CLASSPATH=\${HADOOP_CLASSPATH}:\${TEZ_CONF_DIR}:\${TEZ_JARS}/*:\${TEZ_JARS}/lib/*
ENV
}

write_tez_and_hive_configs() {
    mkdir -p "${TEZ_HOME}/conf" "${HIVE_RUNTIME_DIR}/tmp" || return 40
    cat > "${TEZ_HOME}/conf/tez-site.xml" <<XML
<?xml version="1.0"?>
<configuration>
  <property><name>tez.lib.uris</name><value>hdfs://127.0.0.1:$(hdfs_port)/apps/tez/tez.tar.gz</value></property>
  <property><name>tez.use.cluster.hadoop-libs</name><value>false</value></property>
  <property><name>tez.history.logging.service.class</name><value>org.apache.tez.dag.history.logging.ats.ATSHistoryLoggingService</value></property>
  <property><name>tez.allow.disabled.timeline-domains</name><value>true</value></property>
  <property><name>tez.tez-ui.history-url.base</name><value>http://127.0.0.1:8822/tez-ui</value></property>
</configuration>
XML
    cp -f "${PERF_WORK_DIR}/mysql-connector-java-5.1.49.jar" "${HIVE_PKG_HOME}/lib/" || return 40
    cat > "${HIVE_PKG_HOME}/conf/hive-env.sh" <<ENV
export JAVA_HOME=${JAVA_HOME}
export HADOOP_HOME=${HADOOP_HOME}
export HIVE_CONF_DIR=${HIVE_PKG_HOME}/conf
export TEZ_CONF_DIR=${TEZ_HOME}/conf
export HADOOP_CLASSPATH=\${HADOOP_CLASSPATH}:\${TEZ_CONF_DIR}:${TEZ_HOME}/*:${TEZ_HOME}/lib/*
ENV
    cat > "${HIVE_PKG_HOME}/conf/hive-site.xml" <<XML
<?xml version="1.0"?>
<configuration>
  <property><name>javax.jdo.option.ConnectionURL</name><value>jdbc:mysql://127.0.0.1:$(mariadb_port)/hive?createDatabaseIfNotExist=true&amp;useUnicode=true&amp;characterEncoding=UTF-8</value></property>
  <property><name>javax.jdo.option.ConnectionDriverName</name><value>com.mysql.jdbc.Driver</value></property>
  <property><name>javax.jdo.option.ConnectionUserName</name><value>root</value></property>
  <property><name>javax.jdo.option.ConnectionPassword</name><value></value></property>
  <property><name>hive.metastore.uris</name><value>thrift://127.0.0.1:$(metastore_port)</value></property>
  <property><name>hive.metastore.warehouse.dir</name><value>/user/hive/warehouse</value></property>
  <property><name>hive.execution.engine</name><value>tez</value></property>
  <property><name>hive.tez.container.size</name><value>${HIVE_TEZ_CONTAINER_MB}</value></property>
  <property><name>hive.tez.exec.print.summary</name><value>true</value></property>
  <property><name>hive.exec.local.scratchdir</name><value>${HIVE_RUNTIME_DIR}/tmp</value></property>
  <property><name>hive.exec.scratchdir</name><value>/tmp/hive</value></property>
  <property><name>hive.downloaded.resources.dir</name><value>${HIVE_RUNTIME_DIR}/tmp/resources</value></property>
  <property><name>hive.querylog.location</name><value>${HIVE_RUNTIME_DIR}/tmp</value></property>
  <property><name>hive.server2.logging.operation.log.location</name><value>${HIVE_RUNTIME_DIR}/tmp/operation_logs</value></property>
  <property><name>hive.exec.dynamic.partition.mode</name><value>nonstrict</value></property>
  <property><name>hive.exec.max.dynamic.partitions</name><value>100000</value></property>
  <property><name>hive.server2.thrift.port</name><value>$(hiveserver2_port)</value></property>
  <property><name>hive.metastore.port</name><value>$(metastore_port)</value></property>
</configuration>
XML
    cat > "${ZK_HOME}/conf/zoo.cfg" <<ZK
tickTime=2000
initLimit=10
syncLimit=5
dataDir=${HIVE_RUNTIME_DIR}/zookeeper
clientPort=$(zk_port)
maxClientCnxns=0
ZK
}

mariadb_port() { hn_port 6; }

start_mariadb() {
    local data="${HIVE_RUNTIME_DIR}/mariadb" log="${HIVE_RUNTIME_DIR}/logs/mariadb.log"
    mkdir -p "${data}" "${HIVE_RUNTIME_DIR}/logs" || return 40
    if [[ ! -d "${data}/mysql" ]]; then
        container_exec mariadb-install-db --datadir="${data}" --auth-root-authentication-method=normal \
            --skip-test-db >"${HIVE_RUNTIME_DIR}/logs/mariadb-install.log" 2>&1 || {
            log_message "ERROR: mariadb-install-db failed"; return 40; }
    fi
    container_exec bash -c "nohup mariadbd --datadir='${data}' --socket='${HIVE_RUNTIME_DIR}/mariadb.sock' \
        --port=$(mariadb_port) --bind-address=127.0.0.1 --skip-name-resolve \
        >'${log}' 2>&1 &" || return 40
    local attempts=60
    while (( attempts > 0 )); do
        if container_exec mysqladmin --socket="${HIVE_RUNTIME_DIR}/mariadb.sock" ping >/dev/null 2>&1; then
            return 0
        fi
        sleep 2; ((attempts--))
    done
    log_message "ERROR: MariaDB did not become ready"; return 40
}

start_zookeeper() {
    container_exec env "JAVA_HOME=${JAVA_HOME}" "ZOO_LOG_DIR=${HIVE_RUNTIME_DIR}/logs" \
        "ZOOPIDFILE=${HIVE_RUNTIME_DIR}/zookeeper.pid" \
        "${ZK_HOME}/bin/zkServer.sh" start >/dev/null || return 40
}

format_and_start_hdfs() {
    local conf="${HADOOP_HOME}/etc/hadoop"
    if [[ ! -f "${HIVE_RUNTIME_DIR}/hdfs/nn/current/VERSION" ]]; then
        container_exec env "JAVA_HOME=${JAVA_HOME}" "HADOOP_CONF_DIR=${conf}" \
            "${HADOOP_HOME}/bin/hdfs" namenode -format -force -nonInteractive >/dev/null || {
            log_message "ERROR: HDFS namenode format failed"; return 40; }
    fi
    container_exec env "JAVA_HOME=${JAVA_HOME}" "HADOOP_CONF_DIR=${conf}" \
        "${HADOOP_HOME}/bin/hdfs" --daemon start namenode || return 40
    container_exec env "JAVA_HOME=${JAVA_HOME}" "HADOOP_CONF_DIR=${conf}" \
        "${HADOOP_HOME}/bin/hdfs" --daemon start datanode || return 40
    local attempts=90
    while (( attempts > 0 )); do
        if container_exec env "JAVA_HOME=${JAVA_HOME}" "HADOOP_CONF_DIR=${conf}" \
            "${HADOOP_HOME}/bin/hdfs" dfsadmin -safemode get 2>/dev/null | grep -q "Safe mode is OFF"; then
            return 0
        fi
        sleep 2; ((attempts--))
    done
    log_message "ERROR: HDFS did not leave safe mode"; return 40
}

start_yarn() {
    local conf="${HADOOP_HOME}/etc/hadoop"
    container_exec env "JAVA_HOME=${JAVA_HOME}" "HADOOP_CONF_DIR=${conf}" \
        "${HADOOP_HOME}/bin/yarn" --daemon start resourcemanager || return 40
    container_exec env "JAVA_HOME=${JAVA_HOME}" "HADOOP_CONF_DIR=${conf}" \
        "${HADOOP_HOME}/bin/yarn" --daemon start nodemanager || return 40
}

upload_tez() {
    local conf="${HADOOP_HOME}/etc/hadoop" archive="${PERF_WORK_DIR}/tez.tar.gz"
    ( cd "${TEZ_HOME}" && tar -czf "${archive}" . ) || return 40
    container_exec env "JAVA_HOME=${JAVA_HOME}" "HADOOP_CONF_DIR=${conf}" \
        "${HADOOP_HOME}/bin/hdfs" dfs -mkdir -p /apps/tez >/dev/null || return 40
    container_exec env "JAVA_HOME=${JAVA_HOME}" "HADOOP_CONF_DIR=${conf}" \
        "${HADOOP_HOME}/bin/hdfs" dfs -put -f "${archive}" /apps/tez/tez.tar.gz >/dev/null || return 40
    container_exec env "JAVA_HOME=${JAVA_HOME}" "HADOOP_CONF_DIR=${conf}" \
        "${HADOOP_HOME}/bin/hdfs" dfs -ls /apps/tez/tez.tar.gz >/dev/null || return 40
}

init_hive_schema() {
    container_exec env "JAVA_HOME=${JAVA_HOME}" "HADOOP_HOME=${HADOOP_HOME}" \
        "HADOOP_CONF_DIR=${HADOOP_HOME}/etc/hadoop" "HIVE_CONF_DIR=${HIVE_PKG_HOME}/conf" \
        "PATH=${JAVA_HOME}/bin:${HIVE_PKG_HOME}/bin:/usr/bin:/bin" \
        "${HIVE_PKG_HOME}/bin/schematool" -dbType mysql -initSchema \
        >"${HIVE_RUNTIME_DIR}/logs/schematool.log" 2>&1 || {
        log_message "ERROR: Hive schema initialisation failed"; return 40; }
}

start_hive_services() {
    local logdir="${HIVE_RUNTIME_DIR}/logs"
    container_exec env "JAVA_HOME=${JAVA_HOME}" "HADOOP_HOME=${HADOOP_HOME}" \
        "HADOOP_CONF_DIR=${HADOOP_HOME}/etc/hadoop" "HIVE_CONF_DIR=${HIVE_PKG_HOME}/conf" \
        "PATH=${JAVA_HOME}/bin:${HIVE_PKG_HOME}/bin:/usr/bin:/bin" bash -c \
        "nohup '${HIVE_PKG_HOME}/bin/hive' --service metastore >'${logdir}/metastore.log' 2>&1 &" || return 40
    container_exec env "JAVA_HOME=${JAVA_HOME}" "HADOOP_HOME=${HADOOP_HOME}" \
        "HADOOP_CONF_DIR=${HADOOP_HOME}/etc/hadoop" "HIVE_CONF_DIR=${HIVE_PKG_HOME}/conf" \
        "PATH=${JAVA_HOME}/bin:${HIVE_PKG_HOME}/bin:/usr/bin:/bin" bash -c \
        "nohup '${HIVE_PKG_HOME}/bin/hive' --service hiveserver2 >'${logdir}/hiveserver2.log' 2>&1 &" || return 40
}

database_exists() {
    container_exec env "JAVA_HOME=${JAVA_HOME}" "HADOOP_HOME=${HADOOP_HOME}" \
        "HADOOP_CONF_DIR=${HADOOP_HOME}/etc/hadoop" "HIVE_CONF_DIR=${HIVE_PKG_HOME}/conf" \
        "PATH=${JAVA_HOME}/bin:${HIVE_PKG_HOME}/bin:/usr/bin:/bin" \
        "${HIVE_PKG_HOME}/bin/hive" -e "show databases;" 2>/dev/null | grep -qx "${HIVE_DB_NAME}"
}

# Generate the TPC-DS data set with the preset hive-testbench package when the
# database is not there yet; a data set generated by an earlier run is reused.
ensure_tpcds_data() {
    if database_exists; then
        log_message "database ${HIVE_DB_NAME} already exists; reusing the generated data"
        return 0
    fi
    log_message "generating TPC-DS SF=${HIVE_SCALE} data with hive-testbench (this takes hours)"
    container_exec env "JAVA_HOME=${JAVA_HOME}" "HADOOP_HOME=${HADOOP_HOME}" \
        "HADOOP_CONF_DIR=${HADOOP_HOME}/etc/hadoop" "HIVE_CONF_DIR=${HIVE_PKG_HOME}/conf" \
        "PATH=${JAVA_HOME}/bin:${HIVE_PKG_HOME}/bin:${HADOOP_HOME}/bin:/usr/bin:/bin" \
        "SCALE=${HIVE_SCALE}" "TESTBENCH=${HIVE_TESTBENCH_DIR}" bash -c \
        "cd '${HIVE_TESTBENCH_DIR}' && './tpcds-setup.sh' '${HIVE_SCALE}'" \
        >"${HIVE_RUNTIME_DIR}/logs/tpcds-setup.log" 2>&1 || {
        log_message "ERROR: hive-testbench data generation failed; see ${HIVE_RUNTIME_DIR}/logs/tpcds-setup.log"
        return 40
    }
    database_exists || {
        log_message "ERROR: database ${HIVE_DB_NAME} is still missing after data generation"
        return 40
    }
}

wait_for_services() {
    local deadline=$((SECONDS + HIVE_START_TIMEOUT_SECONDS))
    while (( SECONDS < deadline )); do
        if container_exec bash -c "ss -lnt | grep -q ':$((metastore_port)) '" \
            && container_exec bash -c "ss -lnt | grep -q ':$((hiveserver2_port)) '" \
            && container_exec bash -c "ss -lnt | grep -q ':$((hdfs_port)) '"; then
            return 0
        fi
        sleep 5
    done
    log_message "ERROR: Hive services did not open their ports within ${HIVE_START_TIMEOUT_SECONDS}s"
    return 40
}

start_hive_runtime() {
    initialize_runtime || return $?
    check_hive_container || return $?
    [[ -x "${HADOOP_HOME}/bin/hadoop" && -x "${HIVE_PKG_HOME}/bin/hive" ]] || {
        log_message "ERROR: Hive stack build artifacts are unavailable"; return 40; }
    [[ -d "${HIVE_TESTBENCH_DIR}" ]] || {
        log_message "ERROR: hive-testbench is not staged at ${HIVE_TESTBENCH_DIR}"; return 40; }
    [[ ! -e "${HIVE_RUNTIME_DIR}" ]] || {
        log_message "ERROR: Hive runtime directory is not clean: ${HIVE_RUNTIME_DIR}"; return 20; }
    mkdir -p "${HIVE_RUNTIME_DIR}/logs" "${HIVE_RUNTIME_DIR}/pids" || return 40
    write_hadoop_configs || return $?
    write_tez_and_hive_configs || return $?
    start_mariadb || return $?
    start_zookeeper || return $?
    format_and_start_hdfs || return $?
    start_yarn || return $?
    upload_tez || return $?
    init_hive_schema || return $?
    start_hive_services || return $?
    wait_for_services || return $?
    ensure_tpcds_data || return $?
    log_message "Hive stack ready: HDFS $(hdfs_port), YARN $(yarn_port), metastore $(metastore_port), HiveServer2 $(hiveserver2_port)"
}
