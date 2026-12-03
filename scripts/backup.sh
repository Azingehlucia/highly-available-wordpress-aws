#!/bin/bash
set -Eeuo pipefail
# Load configuration created securely by EC2 user-data
CONFIG_FILE="/etc/wordpress-backup.conf"

if [[ ! -r "$CONFIG_FILE" ]]; then
    echo "ERROR: Backup configuration file is missing."
    exit 1
fi

source "$CONFIG_FILE"

BACKUP_DATE=$(date -u +%Y-%m-%d)
BACKUP_PREFIX="s3://${BACKUP_BUCKET}/daily/${BACKUP_DATE}"
TEMP_DIR=$(mktemp -d)

cleanup() {
    rm -rf "$TEMP_DIR"
}
trap cleanup EXIT

log() {
    echo "[$(date -u '+%Y-%m-%d %H:%M:%S UTC')] $*"
}

# Confirm required commands and directories
for command in aws mysqldump tar gzip; do
    command -v "$command" >/dev/null 2>&1 || {
        log "ERROR: Required command missing: $command"
        exit 1
    }
done

if ! mountpoint -q /var/www/html/wp-content/uploads; then
    log "ERROR: WordPress uploads EFS mount is unavailable."
    exit 1
fi

# Retrieve the database password securely from SSM
DB_PASSWORD=$(aws ssm get-parameter \
    --name "$DB_PASSWORD_PARAMETER" \
    --with-decryption \
    --region "$AWS_REGION" \
    --query 'Parameter.Value' \
    --output text)

# Create a temporary MySQL client configuration
MYSQL_CONFIG="$TEMP_DIR/mysql.cnf"

cat > "$MYSQL_CONFIG" <<EOF
[client]
host=$DB_HOST
user=$DB_USER
password=$DB_PASSWORD
EOF

chmod 600 "$MYSQL_CONFIG"
unset DB_PASSWORD

# Back up WordPress files, including EFS uploads
log "Creating WordPress files backup."

tar -czf "$TEMP_DIR/wordpress-files.tar.gz" \
    --exclude='./wp-config.php' \
    -C /var/www/html \
    .

# Back up the WordPress database
log "Creating MySQL database backup."

mysqldump \
    --defaults-extra-file="$MYSQL_CONFIG" \
    --single-transaction \
    --quick \
    "$DB_NAME" | gzip > "$TEMP_DIR/wordpress-database.sql.gz"

# Upload both backups to the private S3 bucket
log "Uploading backups to S3."

aws s3 cp \
    "$TEMP_DIR/wordpress-files.tar.gz" \
    "$BACKUP_PREFIX/wordpress-files.tar.gz" \
    --region "$AWS_REGION"

aws s3 cp \
    "$TEMP_DIR/wordpress-database.sql.gz" \
    "$BACKUP_PREFIX/wordpress-database.sql.gz" \
    --region "$AWS_REGION"

log "Daily WordPress backup completed successfully."
