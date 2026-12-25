#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "[ERROR] Run as root: sudo ./install.sh"
  exit 1
fi

echo "[*] Ensuring unattended-upgrades is installed..."
apt-get update -qq
DEBIAN_FRONTEND=noninteractive apt-get install -y -qq unattended-upgrades apt-listchanges

echo "[*] Installing Kerlix APT patching configs..."
install -m 0644 50unattended-upgrades /etc/apt/apt.conf.d/50unattended-upgrades
install -m 0644 20auto-upgrades /etc/apt/apt.conf.d/20auto-upgrades

echo "[*] Enabling systemd apt timers..."
systemctl enable --now apt-daily.timer apt-daily-upgrade.timer

echo "[*] Running safe dry-run validation..."
unattended-upgrade --dry-run --debug | tail -n 15

echo "[OK] Automated patching installed. Run ./verify-patching.sh to audit."
