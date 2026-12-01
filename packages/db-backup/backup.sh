#!/bin/sh
set -eu
. /etc/backup.env

TS=$(date +%Y%m%d_%H%M%S)
NAME="${DB_NAME}_${TS}.sql.gz"
OUT="/backup/${NAME}"

echo "[$(date -Iseconds)] start dump ${NAME}"

mysqldump \
  -h "$MYSQL_HOST" -P "$MYSQL_PORT" \
  -u "$MYSQL_USER" -p"$MYSQL_PASSWORD" \
  --single-transaction --quick --routines --triggers --events \
  "$DB_NAME" | gzip > "$OUT"

SIZE=$(stat -c %s "$OUT")
echo "[$(date -Iseconds)] dump ready: ${OUT} (${SIZE} bytes)"

rclone copy "$OUT" "${RCLONE_REMOTE}:${S3_BUCKET}/${BACKUP_PREFIX}/" \
  --s3-storage-class "$S3_STORAGE_CLASS" \
  --retries 5 --low-level-retries 10

echo "[$(date -Iseconds)] uploaded to ${RCLONE_REMOTE}:${S3_BUCKET}/${BACKUP_PREFIX}/${NAME}"

find /backup -maxdepth 1 -name '*.sql.gz' -mtime +"$RETENTION_DAYS" -delete

rclone delete "${RCLONE_REMOTE}:${S3_BUCKET}/${BACKUP_PREFIX}/" \
  --min-age "${RETENTION_DAYS}d" --retries 5 || true

echo "[$(date -Iseconds)] done"