#!/usr/bin/env bash

neo4j_set_resources() {
    local spec="$1" cpus memory heap pagecache database_cpus database_node
    case "${spec}" in
        4C16G) cpus=4; memory=16g; heap=4G; pagecache=8G ;;
        16C64G) cpus=16; memory=64g; heap=16G; pagecache=32G ;;
        *) return 10 ;;
    esac
    local layout
    layout="$(python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); print(d["database_" + sys.argv[2] + "c"],d["database_numa"])' \
        "${RESULTS_DIR}/cpu-layout.json" "${cpus}")" || return 40
    read -r database_cpus database_node <<< "${layout}"
    docker update --cpuset-cpus "${database_cpus}" --cpuset-mems "${database_node}" --cpus "${cpus}" \
        --memory "${memory}" --memory-swap "${memory}" "${NEO4J_DB_ID}" >/dev/null || return 40
    cp -- "${NEO4J_CONF}/base.conf" "${NEO4J_CONF}/neo4j.conf" || return 40
    cat >> "${NEO4J_CONF}/neo4j.conf" <<CONF
dbms.memory.heap.initial_size=${heap}
dbms.memory.heap.max_size=${heap}
dbms.memory.pagecache.size=${pagecache}
dbms.default_listen_address=127.0.0.1
dbms.connector.bolt.listen_address=0.0.0.0:39687
dbms.connector.bolt.advertised_address=neo4j-db:39687
dbms.connector.http.listen_address=127.0.0.1:39474
dbms.connector.https.enabled=false
dbms.jvm.additional=-Xlog:gc*:file=/logs/gc.log:time,uptime,level,tags:filecount=3,filesize=20m
CONF
}

neo4j_bolt_ready() {
    local attempt
    for ((attempt=0; attempt<120; attempt++)); do
        if neo4j_cypher 'RETURN 1 AS ready;' >/dev/null 2>&1; then
            return 0
        fi
        sleep 1
    done
    neo4j_error 'authenticated Bolt readiness check timed out'
    tail -n 40 "${PERF_WORK_DIR}/db-logs/neo4j.log" >&2 || true
    return 40
}

neo4j_check_baseline() {
    local report="$1"
    {
        neo4j_cypher 'SHOW INDEXES YIELD state RETURN count(*) AS indexes, sum(CASE WHEN state = "ONLINE" THEN 1 ELSE 0 END) AS online;' &&
        neo4j_cypher 'MATCH (n) RETURN count(n) AS nodes;' &&
        neo4j_cypher 'MATCH ()-[r]->() RETURN count(r) AS relationships;'
    } | tee "${report}" || return 40
    grep -Eq '^18,[[:space:]]*18$' "${report}" &&
        grep -Fxq '29987835' "${report}" &&
        grep -Fxq '176623433' "${report}" || {
        neo4j_error "SF10 baseline diverges from the supplied report; see ${report}"; return 40;
    }

    # The guide gives aggregate reference counts. Compare each round with the
    # setup counts for each node label and relationship type as well.
    local kind catalog identifiers identifier pattern query=
    for kind in labels relationshipTypes; do
        catalog="$(neo4j_cypher "CALL db.${kind}();")" || return 40
        identifiers="$(sed -nE 's/^"([A-Za-z_][A-Za-z0-9_]*)"$/\1/p' <<< "${catalog}" | LC_ALL=C sort -u)"
        [[ -n "${identifiers}" ]] || { neo4j_error "empty ${kind} catalog"; return 40; }
        while read -r identifier; do
            case "${kind}" in
                labels) pattern="(n:${identifier})" ;;
                relationshipTypes) pattern="()-[n:${identifier}]->()" ;;
            esac
            query+="${query:+ UNION ALL }MATCH ${pattern} RETURN '${kind}:${identifier}' AS category, count(n) AS total"
        done <<< "${identifiers}"
    done
    neo4j_cypher "CALL { ${query} } RETURN category, total ORDER BY category;" |
        tee -a "${report}" || return 40
    local setup="${RESULTS_DIR}/baseline-check.log"
    if [[ "${report}" != "${setup}" ]] && ! cmp -s -- "${setup}" "${report}"; then
        neo4j_error "restored SF10 counts differ from setup; see ${report}"
        return 40
    fi
}

neo4j_snapshot() {
    mkdir -- "${NEO4J_BASELINE}" || return 40
    cp -a --reflink=auto -- "${NEO4J_LIVE}/." "${NEO4J_BASELINE}/" || return 40
    (cd "${NEO4J_BASELINE}" && find . -type f -print0 | LC_ALL=C sort -z | xargs -0 sha256sum) \
        > "${PERF_WORK_DIR}/baseline.sha256"
}

neo4j_restore() {
    [[ -s "${PERF_WORK_DIR}/baseline.sha256" && -d "${NEO4J_BASELINE}" ]] || return 50
    if db_exec neo4j status >/dev/null 2>&1; then
        neo4j_error 'stop the task database before restoring'; return 50
    fi
    find "${NEO4J_LIVE}" -mindepth 1 -maxdepth 1 -exec rm -rf -- {} + || return 50
    cp -a --reflink=auto -- "${NEO4J_BASELINE}/." "${NEO4J_LIVE}/" || return 50
    (cd "${NEO4J_LIVE}" && sha256sum -c --status "${PERF_WORK_DIR}/baseline.sha256") || return 50
}
