#!/bin/sh
set -eu

: "${S3_ACCESS_KEY:?S3_ACCESS_KEY is required}"
: "${S3_SECRET_KEY:?S3_SECRET_KEY is required}"
: "${S3_BUCKET:?S3_BUCKET is required}"
: "${DB_NAME:?DB_NAME is required}"

RCLONE_REMOTE="${RCLONE_REMOTE:-ru-3}"
S3_REGION="${S3_REGION:-ru-3}"
S3_ENDPOINT="${S3_ENDPOINT:-s3.ru-3.storage.selcloud.ru}"

MYSQL_HOST="${MYSQL_HOST:-db}"
MYSQL_PORT="${MYSQL_PORT:-3306}"
RETENTION_DAYS="${RETENTION_DAYS:-30}"
BACKUP_TIME="${BACKUP_TIME:-00:00}"
BACKUP_PREFIX="${BACKUP_PREFIX:-daily}"
S3_STORAGE_CLASS="${S3_STORAGE_CLASS:-ICE}"
INITIAL_DUMP="${INITIAL_DUMP:-0}"
TZ="${TZ:-Europe/Moscow}"

case "$INITIAL_DUMP" in
  0|1) ;;
  *) echo "ERROR: INITIAL_DUMP must be 0 or 1, got '${INITIAL_DUMP}'"; exit 1 ;;
esac

mkdir -p /backup /var/log
ln -sf "/usr/share/zoneinfo/${TZ}" /etc/localtime
echo "$TZ" > /etc/timezone
export TZ

RCLONE_CONFIG_DIR="/root/.config/rclone"
RCLONE_CONFIG_FILE="${RCLONE_CONFIG_DIR}/rclone.conf"
mkdir -p "$RCLONE_CONFIG_DIR"

cat > "$RCLONE_CONFIG_FILE" <<EOF
[${RCLONE_REMOTE}]
type = s3
provider = Other
access_key_id = ${S3_ACCESS_KEY}
secret_access_key = ${S3_SECRET_KEY}
region = ${S3_REGION}
endpoint = https://${S3_ENDPOINT}
acl = private
EOF
chmod 600 "$RCLONE_CONFIG_FILE"
export RCLONE_CONFIG="$RCLONE_CONFIG_FILE"

if rclone lsd "${RCLONE_REMOTE}:" >/dev/null 2>&1; then
  echo "==> rclone auth OK for remote '${RCLONE_REMOTE}'"
else
  echo "WARN: rclone cannot list remote '${RCLONE_REMOTE}' — check keys/endpoint"
fi
if rclone mkdir "${RCLONE_REMOTE}:${S3_BUCKET}" 2>/dev/null; then
  echo "==> bucket '${S3_BUCKET}' ready"
else
  echo "WARN: rclone mkdir failed for '${S3_BUCKET}'"
fi

cat > /etc/backup.env <<EOF
export MYSQL_HOST='${MYSQL_HOST}'
export MYSQL_PORT='${MYSQL_PORT}'
export MYSQL_USER='${MYSQL_USER:-root}'
export MYSQL_PASSWORD='${MYSQL_PASSWORD:-${MYSQL_ROOT_PASSWORD:-}}'
export DB_NAME='${DB_NAME}'
export S3_BUCKET='${S3_BUCKET}'
export RCLONE_REMOTE='${RCLONE_REMOTE}'
export RCLONE_CONFIG='${RCLONE_CONFIG_FILE}'
export BACKUP_PREFIX='${BACKUP_PREFIX}'
export RETENTION_DAYS='${RETENTION_DAYS}'
export S3_STORAGE_CLASS='${S3_STORAGE_CLASS}'
export TZ='${TZ}'
EOF
chmod 600 /etc/backup.env

case "$BACKUP_TIME" in
  [0-2][0-9]:[0-5][0-9]) ;;
  *) echo "ERROR: BACKUP_TIME must be HH:MM, got '${BACKUP_TIME}'"; exit 1 ;;
esac
HH="${BACKUP_TIME%:*}"
MM="${BACKUP_TIME#*:}"
HH=$((10#$HH))
MM=$((10#$MM))

echo "==> remote=${RCLONE_REMOTE} region=${S3_REGION} endpoint=${S3_ENDPOINT}"
echo "==> bucket=${S3_BUCKET} db=${DB_NAME} prefix=${BACKUP_PREFIX} retention=${RETENTION_DAYS}d"
echo "==> schedule: daily at $(printf '%02d:%02d' "$HH" "$MM") ${TZ}"
echo "==> initial_dump=${INITIAL_DUMP}"
echo "==> mysqldump: $(mysqldump --version 2>&1 || true)"

# --- разовый бэкап при старте, если INITIAL_DUMP=1 ---
if [ "$INITIAL_DUMP" = "1" ]; then
  echo "[$(date -Iseconds)] INITIAL_DUMP=1: running backup now (before schedule)"
  if /usr/local/bin/backup.sh >> /var/log/backup.log 2>&1; then
    echo "[$(date -Iseconds)] initial backup OK"
  else
    echo "[$(date -Iseconds)] initial backup FAILED (see /var/log/backup.log) — continuing to schedule"
  fi
else
  echo "[$(date -Iseconds)] INITIAL_DUMP=0: skip initial backup, waiting for schedule"
fi

secs_until_next_run() {
  now_h=$(date +%H); now_m=$(date +%M); now_s=$(date +%S)
  now_h=$((10#$now_h)); now_m=$((10#$now_m)); now_s=$((10#$now_s))
  now_total=$((now_h * 3600 + now_m * 60 + now_s))
  target_total=$((HH * 3600 + MM * 60))
  if [ "$target_total" -le "$now_total" ]; then
    target_total=$((target_total + 86400))
  fi
  echo $((target_total - now_total))
}

echo "==> backup loop started"
while true; do
  SLEEP=$(secs_until_next_run)
  echo "[$(date -Iseconds)] next run in ${SLEEP}s ($(date -d "@$(( $(date +%s) + SLEEP ))" '+%Y-%m-%d %H:%M:%S %Z'))"
  sleep "$SLEEP"
  echo "[$(date -Iseconds)] running backup.sh"
  if /usr/local/bin/backup.sh >> /var/log/backup.log 2>&1; then
    echo "[$(date -Iseconds)] backup OK"
  else
    echo "[$(date -Iseconds)] backup FAILED (see /var/log/backup.log)"
  fi
done