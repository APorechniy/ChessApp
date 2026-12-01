FROM mysql:8.0

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
    rclone \
    tzdata \
    gzip \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /var/log && touch /var/log/backup.log && chmod 600 /var/log/backup.log

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
COPY backup.sh    /usr/local/bin/backup.sh
RUN chmod +x /usr/local/bin/entrypoint.sh /usr/local/bin/backup.sh

VOLUME ["/backup"]

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]