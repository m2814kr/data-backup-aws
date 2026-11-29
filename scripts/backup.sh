
#!/bin/bash

set -Eeuo pipefail

# Configuration
SOURCE_DIR="$HOME/backup-source"
BACKUP_DIR="$HOME/aws-backup-project/backups"
LOG_DIR="$HOME/aws-backup-project/logs"

EC2_USER="ubuntu"
EC2_HOST="${EC2_HOST:?Please set EC2_HOST}"
SSH_KEY="$HOME/.ssh/data-backup-via-shell.pem"
REMOTE_DIR="remote-backups"

TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")
BACKUP_FILE="backup_${TIMESTAMP}.tar.gz"
LOG_FILE="$LOG_DIR/backup.log"

# Create directories
mkdir -p "$BACKUP_DIR" "$LOG_DIR"

# Logging function
log_message() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# Error handling
trap 'log_message "ERROR: Backup failed at line $LINENO"' ERR

log_message "Backup process started"

# Check source directory
if [[ ! -d "$SOURCE_DIR" ]]; then
    log_message "ERROR: Source directory not found"
    exit 1
fi

# Check SSH key
if [[ ! -f "$SSH_KEY" ]]; then
    log_message "ERROR: SSH key not found"
    exit 1
fi

# Create compressed backup
log_message "Creating compressed backup"

tar -czf "$BACKUP_DIR/$BACKUP_FILE" \
    -C "$(dirname "$SOURCE_DIR")" \
    "$(basename "$SOURCE_DIR")"

log_message "Backup archive created: $BACKUP_FILE"

# Upload backup to AWS EC2
log_message "Uploading backup to AWS EC2"

# Generate SHA-256 checksum
log_message "Generating backup checksum..."

(
    cd "$BACKUP_DIR"
    sha256sum "$BACKUP_FILE" > "$BACKUP_FILE.sha256"
)

log_message "Checksum generated successfully."

scp -i "$SSH_KEY" \
    "$BACKUP_DIR/$BACKUP_FILE" \
    "$BACKUP_DIR/$BACKUP_FILE.sha256" \
    "$EC2_USER@$EC2_HOST:$REMOTE_DIR/"

# Backup Retention Policy
# Keep only last 7 days of backups
log_message "Starting remote backup cleanup"

ssh -i "$SSH_KEY" \
    "$EC2_USER@$EC2_HOST" \
    "find '$REMOTE_DIR' -maxdepth 1 -type f -name 'backup_*.tar.gz.sha256' -mmin +10080 -delete"

log_message "Backup uploaded successfully"

log_message "Backup process completed"

