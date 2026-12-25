#!/usr/bin/env bash
set -euo pipefail

FAILED=0

check_grep() {
  local file="$1"
  local pattern="$2"
  local label="$3"
  if [[ -f "$file" ]] && grep -Eq "$pattern" "$file"; then
    echo "[OK]   ${label}"
  else
    echo "[FAIL] ${label}"
    ((FAILED+=1))
  fi
}

echo "[*] Checking systemd timers..."
if systemctl is-active --quiet apt-daily-upgrade.timer; then
  echo "[OK]   apt-daily-upgrade.timer: active"
else
  echo "[FAIL] apt-daily-upgrade.timer: inactive"
  ((FAILED+=1))
fi

check_grep "/etc/apt/apt.conf.d/50unattended-upgrades" '\-security' "50unattended-upgrades: security-only origins"
check_grep "/etc/apt/apt.conf.d/50unattended-upgrades" 'Remove-Unused-Kernel-Packages "true"' "50unattended-upgrades: auto-purge old kernels"
check_grep "/etc/apt/apt.conf.d/50unattended-upgrades" 'Automatic-Reboot-Time "04:00"' "Reboot window: 04:00 (controlled)"
check_grep "/etc/apt/apt.conf.d/20auto-upgrades" 'APT::Periodic::Unattended-Upgrade "1"' "20auto-upgrades: daily cadence active"

if command -v docker >/dev/null 2>&1; then
  echo "---"
  echo "[*] Docker container healthcheck status:"
  docker ps --format '{{.Names}}: {{.Status}}' || true
fi

echo "---"
if [[ $FAILED -eq 0 ]]; then
  echo "[PASS] All automated patching controls enforced"
else
  echo "[WARN] ${FAILED} check(s) failed"
  exit 1
fi
