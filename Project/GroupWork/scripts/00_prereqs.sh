#!/usr/bin/env bash
set -euo pipefail

need_cmd() { command -v "$1" >/dev/null 2>&1; }

echo "== E4L prerequisites check =="

OS="$(uname -s || true)"

if [[ "$OS" == "Linux" ]]; then
  # Detect Debian/Ubuntu
  if [[ -f /etc/os-release ]]; then
    . /etc/os-release
    DIST_ID="${ID:-}"
    DIST_LIKE="${ID_LIKE:-}"
  else
    DIST_ID=""
    DIST_LIKE=""
  fi

  if [[ "$DIST_ID" == "ubuntu" || "$DIST_ID" == "debian" || "$DIST_LIKE" == *"debian"* ]]; then
    echo "Detected Debian/Ubuntu host. Installing missing dependencies via apt."

    # Collect missing tools
    missing=()
    need_cmd vagrant || missing+=("vagrant")
    need_cmd VBoxManage || missing+=("virtualbox")
    need_cmd ansible || missing+=("ansible")
    need_cmd git || missing+=("git")
    need_cmd curl || missing+=("curl")

    if [[ "${#missing[@]}" -eq 0 ]]; then
      echo "All required tools already installed."
      exit 0
    fi

    echo "Missing: ${missing[*]}"
    echo "Requesting sudo to install prerequisites..."
    sudo -v

    sudo apt-get update -y

    # Install packages (best-effort mapping)
    pkgs=()
    for m in "${missing[@]}"; do
      case "$m" in
        virtualbox) pkgs+=("virtualbox") ;;
        *) pkgs+=("$m") ;;
      esac
    done

    sudo apt-get install -y "${pkgs[@]}"

    echo
    echo "Installed. Versions:"
    vagrant --version || true
    VBoxManage --version || true
    ansible --version || true
    git --version || true
    curl --version | head -n 1 || true

    echo
    echo "NOTE: If VirtualBox complains later, enable virtualization in BIOS/UEFI."
    exit 0
  fi

  echo "Linux detected but not Debian/Ubuntu-like."
  echo "Please install manually:"
  echo "  - VirtualBox"
  echo "  - Vagrant"
  echo "  - Ansible"
  echo "  - Git"
  echo "  - curl"
  exit 1
fi

if [[ "$OS" == "Darwin" ]]; then
  echo "macOS detected."
  echo "Install manually (recommended):"
  echo "  - VirtualBox (or another provider)"
  echo "  - Vagrant"
  echo "  - Ansible (brew install ansible)"
  echo "  - Git + curl (already present on most macOS)"
  exit 1
fi

if [[ "$OS" == MINGW* || "$OS" == MSYS* || "$OS" == CYGWIN* ]]; then
  echo "Windows detected."
  echo "Install manually:"
  echo "  - VirtualBox"
  echo "  - Vagrant"
  echo "  - Git for Windows"
  echo "Then run scripts from Git Bash or WSL."
  exit 1
fi

echo "Unknown OS: $OS"
exit 1
