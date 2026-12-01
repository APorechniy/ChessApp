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
  --ssl-mode=DISABLED \
  --single-transaction --quick --routines --triggers --events \
  "$DB_NAME" | gzip > "$OUT"

SIZE=$(stat -c %s "$OUT")
if [ "$SIZE" -lt 1024 ]; then
  echo "[$(date -Iseconds)] ERROR: dump too small (${SIZE} bytes), abort"
  rm -f "$OUT"
  exit 1
fi
echo "[$(date -Iseconds)] dump ready: ${OUT} (${SIZE} bytes)"

rclone --config "$RCLONE_CONFIG" copy "$OUT" "${RCLONE_REMOTE}:${S3_BUCKET}/${BACKUP_PREFIX}/" \
  --s3-storage-class "$S3_STORAGE_CLASS" \
  --retries 5 --low-level-retries 10

echo "[$(date -Iseconds)] uploaded to ${RCLONE_REMOTE}:${S3_BUCKET}/${BACKUP_PREFIX}/${NAME}"

find /backup -maxdepth 1 -name '*.sql.gz' -mtime +"$RETENTION_DAYS" -delete

rclone --config "$RCLONE_CONFIG" delete "${RCLONE_REMOTE}:${S3_BUCKET}/${BACKUP_PREFIX}/" \
  --min-age "${RETENTION_DAYS}d" --retries 5 || true

echo "[$(date -Iseconds)] done"