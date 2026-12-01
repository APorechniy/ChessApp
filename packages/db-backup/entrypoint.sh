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
BACKUP_CRON="${BACKUP_CRON:-0 0 * * *}"
BACKUP_PREFIX="${BACKUP_PREFIX:-daily}"
S3_STORAGE_CLASS="${S3_STORAGE_CLASS:-ICE}"
TZ="${TZ:-Europe/Moscow}"

# --- TZ ---
mkdir -p /backup /var/log
ln -sf "/usr/share/zoneinfo/${TZ}" /etc/localtime
echo "$TZ" > /etc/timezone
export TZ

# --- rclone config туда, где rclone ищет по умолчанию ---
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

# --- проверка авторизации и бакета ---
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

# --- crontab в spool (dcron читает именно отсюда) ---
# SHELL и PATH обязательны: dcron запускает команду через fork/exec,
# без PATH он не найдёт sh/backup.sh -> "setpgid/fork: No such file or directory"
CRONTAB_FILE="/var/spool/cron/crontabs/root"
mkdir -p "$(dirname "$CRONTAB_FILE")"
cat > "$CRONTAB_FILE" <<EOF
SHELL=/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
${BACKUP_CRON} . /etc/backup.env && /usr/local/bin/backup.sh >> /var/log/backup.log 2>&1
EOF

# dcron требует, чтобы crontab принадлежал root и был 600
chown root:root "$CRONTAB_FILE"
chmod 600 "$CRONTAB_FILE"

# права на spool и лог
chown -R root:root /var/spool/cron
chmod 700 /var/spool/cron/crontabs
chmod 600 /var/log/backup.log

echo "==> remote=${RCLONE_REMOTE} region=${S3_REGION} endpoint=${S3_ENDPOINT}"
echo "==> bucket=${S3_BUCKET} db=${DB_NAME} prefix=${BACKUP_PREFIX} retention=${RETENTION_DAYS}d cron=${BACKUP_CRON}"
echo "==> rclone config: ${RCLONE_CONFIG_FILE}"
echo "==> crontab (${CRONTAB_FILE}):"
cat "$CRONTAB_FILE"
ls -l "$CRONTAB_FILE"

echo "==> starting crond (foreground)"
exec crond -f -l 8 -L /dev/stderr