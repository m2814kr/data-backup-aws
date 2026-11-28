
#!/bin/bash

set -Eeuo pipefail

# =====================================
# Configuration
# =====================================

PROJECT_DIR="$HOME/aws-backup-project"
LOG_DIR="$PROJECT_DIR/logs"
DOWNLOAD_DIR="$HOME/restore-downloads"
RESTORE_BASE_DIR="$HOME/restored-backups"

EC2_USER="ubuntu"
EC2_HOST="${EC2_HOST:?Please set EC2_HOST}"
SSH_KEY="$HOME/.ssh/data-backup-via-shell.pem"
REMOTE_DIR="remote-backups"

mkdir -p "$LOG_DIR" "$DOWNLOAD_DIR" "$RESTORE_BASE_DIR"

LOG_FILE="$LOG_DIR/restore.log"

# =====================================
# Logging
# =====================================

log_message() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

trap 'log_message "ERROR: Restore failed at line $LINENO"' ERR

# =====================================
# Validate SSH key
# =====================================

if [[ ! -f "$SSH_KEY" ]]; then
    log_message "ERROR: SSH key not found: $SSH_KEY"
    exit 1
fi

# =====================================
# Fetch available backups from EC2
# =====================================

log_message "Fetching available backups from EC2..."

REMOTE_FILES=$(ssh -i "$SSH_KEY" \
    "$EC2_USER@$EC2_HOST" \
    "find '$REMOTE_DIR' -maxdepth 1 -type f -name 'backup_*.tar.gz' -printf '%f\n' | sort -r")

if [[ -z "$REMOTE_FILES" ]]; then
    log_message "No backups found on EC2."
    exit 1
fi

mapfile -t BACKUP_LIST <<< "$REMOTE_FILES"

# =====================================
# Select backup
# =====================================

if [[ $# -ge 1 ]]; then
    BACKUP_FILE="$1"

    if [[ ! "$BACKUP_FILE" =~ ^backup_[A-Za-z0-9_-]+\.tar\.gz$ ]]; then
        log_message "ERROR: Invalid backup filename."
        exit 1
    fi
else
    echo
    echo "Available backups:"
    echo "-------------------------"

    for i in "${!BACKUP_LIST[@]}"; do
        echo "$((i + 1)). ${BACKUP_LIST[$i]}"
    done

    echo
    read -r -p "Enter backup number to restore: " CHOICE

    if [[ ! "$CHOICE" =~ ^[0-9]+$ ]] ||
       (( CHOICE < 1 || CHOICE > ${#BACKUP_LIST[@]} )); then
        log_message "ERROR: Invalid selection."
        exit 1
    fi

    BACKUP_FILE="${BACKUP_LIST[$((CHOICE - 1))]}"
fi

log_message "Selected backup: $BACKUP_FILE"

# =====================================
# Download backup from EC2
# =====================================

LOCAL_ARCHIVE="$DOWNLOAD_DIR/$BACKUP_FILE"

log_message "Downloading backup from EC2..."

scp -i "$SSH_KEY" \
    "$EC2_USER@$EC2_HOST:$REMOTE_DIR/$BACKUP_FILE" \
    "$LOCAL_ARCHIVE"

log_message "Backup downloaded successfully."

# =====================================
# Validate archive
# =====================================

log_message "Validating backup archive..."

tar -tzf "$LOCAL_ARCHIVE" > /dev/null

while IFS= read -r ENTRY; do
    if [[ "$ENTRY" == /* ||
          "$ENTRY" == ".." ||
          "$ENTRY" == ../* ||
          "$ENTRY" == */../* ||
          "$ENTRY" == */.. ]]; then
        log_message "ERROR: Unsafe path found in archive: $ENTRY"
        exit 1
    fi
done < <(tar -tzf "$LOCAL_ARCHIVE")

log_message "Archive validation successful."

# =====================================
# Extract to a new restore directory
# =====================================

TIMESTAMP=$(date '+%Y%m%d_%H%M%S')
RESTORE_DIR="$RESTORE_BASE_DIR/restore_$TIMESTAMP"

mkdir -p "$RESTORE_DIR"

log_message "Extracting backup to: $RESTORE_DIR"

tar -xzf "$LOCAL_ARCHIVE" \
    -C "$RESTORE_DIR" \
    --no-same-owner

log_message "Restore completed successfully!"
log_message "Restored files are available at: $RESTORE_DIR"

