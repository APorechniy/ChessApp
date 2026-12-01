FROM alpine:3.24.4

ARG SUPERCRONIC_VERSION=v0.2.33
ARG TARGETARCH

RUN apk add --no-cache \
    mysql-client rclone tzdata gzip ca-certificates bash curl \
    && curl -fsSLo /usr/local/bin/supercronic \
    "https://github.com/aptible/supercronic/releases/download/${SUPERCRONIC_VERSION}/supercronic-linux-${TARGETARCH}" \
    && chmod +x /usr/local/bin/supercronic \
    && rm -rf /var/cache/apk/*

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
COPY backup.sh    /usr/local/bin/backup.sh
RUN chmod +x /usr/local/bin/entrypoint.sh /usr/local/bin/backup.sh

VOLUME ["/backup"]

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]