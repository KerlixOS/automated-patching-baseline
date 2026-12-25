![Automated Patching and Healthchecks Overview](banner10p1.jpg)

# Automated Patching & Docker Healthcheck Chain Baseline

A production-ready baseline for keeping Debian/Ubuntu servers patched automatically without feature drift—paired with a Docker Compose healthcheck chain so containers recover cleanly in the right order after controlled kernel reboots.

## Architecture & Controls

- **Step 01 — Security-Only Patching (`50unattended-upgrades`)** — Applies CVE and kernel security fixes only, purges old kernels so `/boot` never fills, and schedules required reboots at `04:00`.
- **Step 02 — Daily Cadence (`20auto-upgrades`)** — Refreshes package lists daily, autocleans `.deb` cache weekly, and validates cleanly with `--dry-run`.
- **Step 03 — Docker Healthcheck Chain (`docker-compose.yml`)** — Uses real readiness probes (`pg_isready`) + `depends_on: condition: service_healthy` + `restart: unless-stopped` to eliminate post-reboot crash loops.
- **Step 04 — Live Verification (`verify-patching.sh`)** — Audits systemd timers, APT rules, and live Docker health statuses in one command.

---

## Step 01 — Configure Unattended-Upgrades

![Step 01 Unattended-Upgrades](banner10p2.jpg)

Restricts automatic upgrades strictly to `-security` repositories, cleans unused kernels automatically, and enforces a controlled `04:00` off-peak reboot window.

---

## Step 02 — APT Periodic Schedule & Dry-Run

![Step 02 APT Periodic Schedule](banner10p3.jpg)

Activates the daily update/upgrade cycle, prunes stale package archives every 7 days, and validates the configuration safely with `unattended-upgrade --dry-run --debug`.

---

## Step 03 — Docker Healthcheck Recovery Chain

![Step 03 Docker Healthcheck Chain](banner10p4.jpg)

Ensures dependent application containers wait for actual database readiness (`service_healthy`) instead of just container PID startup after a host reboot.

---

## Step 04 — Deploy & Audit Live

![Step 04 Verify and Audit Live](banner10p5.jpg)

Clone the repository, install the APT configs, and verify both patching timers and Docker container health:

```bash
git clone [https://github.com/KerlixOS/automated-patching-baseline.git](https://github.com/KerlixOS/automated-patching-baseline.git)
cd automated-patching-baseline
chmod +x install.sh verify-patching.sh
sudo ./install.sh
./verify-patching.sh
```

> **Observability Pairing:** Combine this baseline with [`KerlixOS/grafana-security-alerts`](https://github.com/KerlixOS/grafana-security-alerts) so your `04:00` kernel patch reboots trigger a verifiable Telegram notification—confirming the host rebooted on schedule and came back healthy.
