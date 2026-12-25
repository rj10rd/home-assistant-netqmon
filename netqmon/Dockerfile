ARG BUILD_FROM=ghcr.io/jarvis2f/netqmon:v1.2.2
FROM ${BUILD_FROM}

RUN apt-get update && apt-get install -y --no-install-recommends \
    jq openssl \
    && rm -rf /var/lib/apt/lists/*

COPY rootfs/ /

RUN chmod +x /usr/local/bin/ha-entrypoint.sh

ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/ha-entrypoint.sh"]
