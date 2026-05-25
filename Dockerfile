FROM python:3.13-slim

ARG IMMUANNOT_REFDATA_URL="https://zenodo.org/records/10948964/files/Data-2024Feb02.tar.gz?download=1"
ARG IMMUANNOT_REFDATA_DIR=Data-2024Feb02

ENV IMMUANNOT_HOME=/opt/immuannot
ENV IMMUANNOT_SCRIPTS=/opt/immuannot/scripts
ENV IMMUANNOT_REFDIR=/refdata/${IMMUANNOT_REFDATA_DIR}

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      bash \
      bzip2 \
      ca-certificates \
      curl \
      gzip \
      minimap2 && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

RUN mkdir -p /refdata && \
    curl -L "${IMMUANNOT_REFDATA_URL}" | tar -xzvf - -C /refdata

WORKDIR ${IMMUANNOT_HOME}
COPY scripts.pub.v3/ ${IMMUANNOT_SCRIPTS}/

RUN chmod +x ${IMMUANNOT_SCRIPTS}/*.sh && \
    mkdir -p /work

WORKDIR /work
ENTRYPOINT ["bash", "/opt/immuannot/scripts/immuannot.sh"]
