#!/usr/bin/env bash
set -euo pipefail

export E4L_VM_IP="${E4L_VM_IP:-192.168.56.9}"

# Ensure host has required tools (Linux Debian/Ubuntu auto-installs)
./scripts/00_prereqs.sh || true

echo "[1/3] Starting VM + provisioning..."
vagrant up --provision

echo "[2/3] GitLab should be available at: http://${E4L_VM_IP}"
echo "[3/3] Next: get root password -> scripts/02_show_root_pw.sh"
