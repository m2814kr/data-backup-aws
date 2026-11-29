# AWS Automated Backup and Restore System

## Project Overview

This project automates the backup of local files from a WSL Ubuntu environment to an AWS EC2 instance using Bash scripting. It includes scheduled backups, remote storage, backup retention, SHA-256 integrity verification, and restore functionality.

## Architecture

![Project Architecture](docs/Architecture.png)
- **Local Environment:** WSL Ubuntu
- **Cloud Platform:** AWS
- **Compute:** Amazon EC2 (Ubuntu)
- **Automation:** Bash Shell Scripting
- **Scheduling:** Cron
- **File Transfer:** SSH and SCP
- **Integrity:** SHA-256 checksum
- **Version Control:** Git and GitHub

## Project Features

1. Automated backup creation using `backup.sh`.
2. Secure transfer of backup archives to AWS EC2 using SCP.
3. Scheduled backups using Cron.
4. Automatic deletion of backups older than 7 days.
5. SHA-256 checksum generation and verification.
6. Backup restoration using `restore.sh`.
7. Logging of backup and restore activities.
8. GitHub version control.

## Project Structure

```text
aws-backup-project/
├── scripts/
│   ├── backup.sh
│   └── restore.sh
├── backups/
├── logs/
├── .gitignore
└── README.md
```

## Setup Requirements

- Ubuntu on WSL
- AWS account
- AWS EC2 Ubuntu instance
- SSH private key
- Git
- Cron
- Bash utilities: tar, sha256sum, ssh and scp

## Configuration

Set your EC2 public IP when running the scripts:

```bash
EC2_HOST="YOUR_EC2_PUBLIC_IP" /bin/bash scripts/backup.sh
```

For restoration:

```bash
EC2_HOST="YOUR_EC2_PUBLIC_IP" /bin/bash scripts/restore.sh
```

Replace `YOUR_EC2_PUBLIC_IP` with your EC2 instance's public IP.

## Cron Scheduling

Example daily backup at 2 AM:

```cron
0 2 * * * EC2_HOST=YOUR_EC2_PUBLIC_IP /bin/bash /home/devops/aws-backup-project/scripts/backup.sh >> /home/devops/aws-backup-project/logs/cron.log 2>&1
```

Note: Cron jobs in WSL run only while the WSL environment and Cron service are active.

## Backup Retention

The project keeps backups for the latest 7 days and removes older backup archives and their checksum files from EC2.

## Security

- SSH key-based authentication.
- Private SSH keys excluded from Git.
- Backup archives and logs excluded from Git.
- SHA-256 integrity verification before restoration.
- Restored data extracted into a separate directory.

## Learning Outcomes

- Linux shell scripting
- AWS EC2 management
- SSH and SCP
- Cron job automation
- Backup and restore workflows
- Data integrity verification
- Git and GitHub

## Future Improvements

- Email or SNS notifications.
- AWS S3 backup storage.
- CloudWatch monitoring.
- Automated restore testing.

## Author

Created as a hands-on DevOps learning project
