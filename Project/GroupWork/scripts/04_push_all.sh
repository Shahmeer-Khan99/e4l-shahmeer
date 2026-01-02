#!/usr/bin/env bash
set -euo pipefail

export E4L_VM_IP="${E4L_VM_IP:-192.168.56.9}"
export E4L_GIT_USER="${E4L_GIT_USER:-}"
export E4L_GIT_TOKEN="${E4L_GIT_TOKEN:-}"

if [[ -z "$E4L_GIT_USER" || -z "$E4L_GIT_TOKEN" ]]; then
  echo "ERROR: Set E4L_GIT_USER and E4L_GIT_TOKEN (GitLab Personal Access Token)."
  echo "Example:"
  echo '  E4L_GIT_USER="shahmeer" E4L_GIT_TOKEN="xxxx" ./scripts/04_push_all.sh'
  exit 1
fi

# URL-encode token a bit (handles @ and : safely enough for most tokens)
ENC_TOKEN="${E4L_GIT_TOKEN//@/%40}"
ENC_TOKEN="${ENC_TOKEN//:/%3A}"

BASE="http://${E4L_VM_IP}/nothing"
AUTH_BASE="http://${E4L_GIT_USER}:${ENC_TOKEN}@${E4L_VM_IP}/nothing"

echo "Pushing backend..."
cd lu.uni.e4l.platform.api.dev
git remote remove origin 2>/dev/null || true
git remote add origin "${AUTH_BASE}/lu.uni.e4l.platform.api.dev.git"
git push -u origin master

echo "Pushing frontend..."
cd ../lu.uni.e4l.platform.frontend.dev
git remote remove origin 2>/dev/null || true
git remote add origin "${AUTH_BASE}/lu.uni.e4l.platform.frontend.dev.git"
git push -u origin master

echo "Done."
