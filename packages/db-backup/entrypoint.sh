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

mkdir -p /config/rclone /backup /var/log
ln -sf /usr/share/zoneinfo/$TZ /etc/localtime
echo "$TZ" > /etc/timezone

cat > /config/rclone/rclone.conf <<EOF
[${RCLONE_REMOTE}]
type = s3
provider = Other
access_key_id = ${S3_ACCESS_KEY}
secret_access_key = ${S3_SECRET_KEY}
region = ${S3_REGION}
endpoint = https://${S3_ENDPOINT}
acl = private
EOF
chmod 600 /config/rclone/rclone.conf

rclone mkdir "${RCLONE_REMOTE}:${S3_BUCKET}" || true

cat > /etc/backup.env <<EOF
export MYSQL_HOST='${MYSQL_HOST}'
export MYSQL_PORT='${MYSQL_PORT}'
export MYSQL_USER='${MYSQL_USER:-root}'
export MYSQL_PASSWORD='${MYSQL_PASSWORD:-${MYSQL_ROOT_PASSWORD:-}}'
export DB_NAME='${DB_NAME}'
export S3_BUCKET='${S3_BUCKET}'
export RCLONE_REMOTE='${RCLONE_REMOTE}'
export BACKUP_PREFIX='${BACKUP_PREFIX}'
export RETENTION_DAYS='${RETENTION_DAYS}'
export S3_STORAGE_CLASS='${S3_STORAGE_CLASS}'
export TZ='${TZ}'
EOF
chmod 600 /etc/backup.env

echo "${BACKUP_CRON} . /etc/backup.env && /usr/local/bin/backup.sh >> /var/log/backup.log 2>&1" > /etc/crontabs/root

echo "==> remote=${RCLONE_REMOTE} region=${S3_REGION} endpoint=${S3_ENDPOINT}"
echo "==> bucket=${S3_BUCKET} db=${DB_NAME} prefix=${BACKUP_PREFIX} retention=${RETENTION_DAYS}d cron=${BACKUP_CRON}"

exec crond -f -l 2