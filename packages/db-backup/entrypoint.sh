#!/bin/sh
set -eu

# --- обязательные ---
: "${S3_ACCESS_KEY:?S3_ACCESS_KEY is required}"
: "${S3_SECRET_KEY:?S3_SECRET_KEY is required}"
: "${S3_BUCKET:?S3_BUCKET is required}"
: "${DB_NAME:?DB_NAME is required}"

# --- дефолты ---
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
ln -sf "/usr/share/zoneinfo/${TZ}" /etc/localtime
echo "$TZ" > /etc/timezone

# --- rclone config: пишем туда, где rclone ищет по умолчанию ---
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

# Явно указываем rclone, где конфиг (страховка от нестандартного $HOME)
export RCLONE_CONFIG="$RCLONE_CONFIG_FILE"

# --- проверка авторизации и создание бакета ---
if rclone lsd "${RCLONE_REMOTE}:" >/dev/null 2>&1; then
  echo "==> rclone auth OK for remote '${RCLONE_REMOTE}'"
else
  echo "WARN: rclone cannot list remote '${RCLONE_REMOTE}' — check keys/endpoint"
fi

if rclone mkdir "${RCLONE_REMOTE}:${S3_BUCKET}" 2>/dev/null; then
  echo "==> bucket '${S3_BUCKET}' ready"
else
  echo "WARN: rclone mkdir failed for '${S3_BUCKET}' (may already exist or perms issue)"
fi

# --- env-файл для backup.sh ---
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
# SHELL и PATH обязательны: supercronic запускает команду через fork/exec,
# и без PATH он не найдёт sh/backup.sh -> "Failed to fork exec: no such file or directory"
cat > /etc/crontab.supercronic <<EOF
SHELL=/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
${BACKUP_CRON} . /etc/backup.env && /usr/local/bin/backup.sh >> /var/log/backup.log 2>&1
EOF

echo "==> remote=${RCLONE_REMOTE} region=${S3_REGION} endpoint=${S3_ENDPOINT}"
echo "==> bucket=${S3_BUCKET} db=${DB_NAME} prefix=${BACKUP_PREFIX} retention=${RETENTION_DAYS}d cron=${BACKUP_CRON}"
echo "==> rclone config: ${RCLONE_CONFIG_FILE}"
echo "==> crontab:"
cat /etc/crontab.supercronic

echo "==> starting supercronic"
exec supercronic -passthrough-logs /etc/crontab.supercronic