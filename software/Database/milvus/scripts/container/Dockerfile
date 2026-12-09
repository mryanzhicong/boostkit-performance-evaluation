ARG BASE_IMAGE
FROM ${BASE_IMAGE}

LABEL boostkit.case="milvus" \
      boostkit.milvus.version="2.5.4"

ENV LD_LIBRARY_PATH=/milvus/lib:/opt/openEuler/gcc-toolset-12/root/usr/lib64 \
    ETCD_USE_EMBED=true \
    ETCD_DATA_DIR=/var/lib/milvus/etcd \
    ETCD_CONFIG_PATH=/milvus/configs/advanced/etcd.yaml \
    COMMON_STORAGE_TYPE=local \
    LOCAL_STORAGE_PATH=/var/lib/milvus/data \
    DEPLOY_MODE=STANDALONE

# Milvus 2.5.4 is built with GCC 12 and needs the openEuler 22.03 EPOL
# gcc-toolset-12 libstdc++ (GLIBCXX_3.4.30); libaio and the numa/gomp runtime
# libraries are the remaining runtime dependencies.
RUN dnf install -y \
        gcc-toolset-12-libstdc++ \
        libaio \
        numactl-libs \
        libgomp \
        libatomic \
        openblas \
        libcurl \
        openssl-libs \
        zlib \
        curl \
        tar \
        xz \
    && dnf clean all

COPY milvus-runtime.tar.gz /tmp/milvus-runtime.tar.gz
RUN tar -xzf /tmp/milvus-runtime.tar.gz -C / \
    && rm -f /tmp/milvus-runtime.tar.gz \
    && test -x /milvus/bin/milvus

COPY start-milvus.sh /opt/boostkit/start-milvus.sh
RUN chmod 0755 /opt/boostkit/start-milvus.sh

WORKDIR /milvus
CMD ["/opt/boostkit/start-milvus.sh"]
