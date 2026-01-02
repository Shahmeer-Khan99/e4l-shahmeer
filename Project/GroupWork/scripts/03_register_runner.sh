#!/usr/bin/env bash
set -euo pipefail

export E4L_VM_IP="${E4L_VM_IP:-192.168.56.9}"
GITLAB_URL="http://${E4L_VM_IP}"

TOKEN="${1:-${E4L_RUNNER_TOKEN:-}}"
if [ -z "$TOKEN" ]; then
  echo "Usage: $0 <GROUP_RUNNER_TOKEN>"
  echo "or: export E4L_RUNNER_TOKEN=... and run again"
  exit 1
fi

vagrant ssh -c "sudo gitlab-runner register --non-interactive \
  --url '${GITLAB_URL}' \
  --registration-token '${TOKEN}' \
  --executor shell \
  --description 'e4l-group-runner' \
  --tag-list 'e4l-server' \
  --run-untagged='true' \
  --locked='false'"
