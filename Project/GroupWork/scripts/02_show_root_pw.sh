#!/usr/bin/env bash
set -euo pipefail
vagrant ssh -c "sudo cat /etc/gitlab/initial_root_password || true"
