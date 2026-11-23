
# Automated Local to AWS EC2 Backup System

## Project Overview

This project automates the backup of local files and
folders from a Windows WSL Ubuntu environment to an
AWS EC2 Linux server using Bash shell scripting.

## Technologies Used

- Linux (Ubuntu WSL)
- Bash Shell Scripting
- AWS EC2
- SSH
- SCP
- Tar and Gzip
- Git and GitHub
- Cron

## Architecture

Local WSL Machine
       |
       v
   Bash Script
       |
       v
  Tar + Gzip
       |
       v
   SSH / SCP
       |
       v
 AWS EC2 Server
       |
       v
 Remote Backup Storage

## Features

- Automated file and folder backup
- Compression using tar and gzip
- Timestamp-based backup filenames
- Secure transfer using SSH/SCP
- Backup logs
- Error handling
- Daily scheduling using Cron (planned)

## Project Structure

aws-backup-project/
|
|-- scripts/
|   |-- backup.sh
|
|-- backups/
|-- logs/
|-- .gitignore
|-- README.md

## Setup

### 1. Install dependencies

sudo apt update
sudo apt install openssh-client tar gzip git cron -y

### 2. Configure SSH

Place your EC2 private key inside ~/.ssh/

chmod 400 ~/.ssh/backup-key.pem

### 3. Configure EC2

Create the remote backup directory:

mkdir -p ~/remote-backups

### 4. Run backup

cd ~/aws-backup-project

EC2_HOST="YOUR_EC2_PUBLIC_IP" ./scripts/backup.sh

## Verify Backup

Login to EC2:

ssh -i ~/.ssh/backup-key.pem ubuntu@YOUR_EC2_PUBLIC_IP

Check:

ls -lh ~/remote-backups/

## Author

Mohit

## Project Type

DevOps / Cloud Automation Project
