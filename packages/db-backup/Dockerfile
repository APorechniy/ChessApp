FROM alpine:3.20

RUN apk add --no-cache \
    mariadb-client \
    rclone \
    tzdata \
    gzip \
    ca-certificates \
    && rm -rf /var/cache/apk/*

RUN mkdir -p /var/log && touch /var/log/backup.log && chmod 600 /var/log/backup.log

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
COPY backup.sh    /usr/local/bin/backup.sh
RUN chmod +x /usr/local/bin/entrypoint.sh /usr/local/bin/backup.sh

VOLUME ["/backup"]

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]