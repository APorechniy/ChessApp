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
BACKUP_CRON="${BACKUP_CRON:-0 3 * * *}"
BACKUP_PREFIX="${BACKUP_PREFIX:-daily}"
S3_STORAGE_CLASS="${S3_STORAGE_CLASS:-ICE}"
TZ="${TZ:-Europe/Moscow}"

# --- TZ ---
mkdir -p /config/rclone /backup /var/log
ln -sf /usr/share/zoneinfo/$TZ /etc/localtime
echo "$TZ" > /etc/timezone

# --- rclone config: пишем ТУДА, ГДЕ rclone его ищет ---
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

# Явно говорим rclone, где конфиг — на случай нестандартного $HOME
export RCLONE_CONFIG="$RCLONE_CONFIG_FILE"

# --- проверка/создание бакета (теперь конфиг виден) ---
if rclone lsd "${RCLONE_REMOTE}:" >/dev/null 2>&1; then
  echo "==> rclone auth OK for remote '${RCLONE_REMOTE}'"
else
  echo "WARN: rclone cannot list remote '${RCLONE_REMOTE}', check keys/endpoint"
fi
rclone mkdir "${RCLONE_REMOTE}:${S3_BUCKET}" \
  && echo "==> bucket '${S3_BUCKET}' ready" \
  || echo "WARN: rclone mkdir failed (bucket may already exist or perms issue)"

# --- env для backup.sh ---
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

# --- crontab для supercronic ---
echo "${BACKUP_CRON} . /etc/backup.env && /usr/local/bin/backup.sh >> /var/log/backup.log 2>&1" > /etc/crontab.supercronic

echo "==> remote=${RCLONE_REMOTE} region=${S3_REGION} endpoint=${S3_ENDPOINT}"
echo "==> bucket=${S3_BUCKET} db=${DB_NAME} prefix=${BACKUP_PREFIX} retention=${RETENTION_DAYS}d cron=${BACKUP_CRON}"
echo "==> rclone config: ${RCLONE_CONFIG_FILE}"

exec supercronic -passthrough-logs /etc/crontab.supercronic