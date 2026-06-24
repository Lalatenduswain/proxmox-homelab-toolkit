<div align="center">

# 🏠 Proxmox Homelab Toolkit

**One interactive script for the boring-but-essential Proxmox VE chores** — repo setup, updates, backups, SSH hardening, and a health overview. Safe by design: every change is confirmed and every config is backed up first.

[![Shell](https://img.shields.io/badge/shell-bash-121011?logo=gnu-bash&logoColor=white)](#)
[![Proxmox VE](https://img.shields.io/badge/Proxmox-VE%207%2F8-E57000?logo=proxmox&logoColor=white)](#)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Sponsor](https://img.shields.io/badge/Sponsor-%E2%9D%A4-db61a2?logo=githubsponsors)](https://github.com/sponsors/Lalatenduswain)

</div>

---

## Why

Every fresh Proxmox node needs the same first-hour ritual: kill the enterprise repo nag, add the no-subscription repo, update, set up backups, lock down SSH. This toolkit does it from **one menu** — no copy-pasting commands from ten browser tabs, and **nothing runs without you saying yes**.

## Features

| # | What it does |
|---|---|
| 1 | **Configure APT repos** — disable enterprise repo, enable `pve-no-subscription` (auto-detects your Debian codename) |
| 2 | **Update & upgrade** — `apt update && dist-upgrade`, confirmed |
| 3 | **Backup all guests** — `vzdump` snapshot of every VM + LXC, zstd-compressed |
| 4 | **SSH hardening quick wins** — key-based root login, with a config backup |
| 5 | **Health overview** — version, load, memory, disk, running guests at a glance |

> Every edited file (`sshd_config`, repo lists, …) is copied to `/var/backups/homelab-toolkit/` **before** any change, so you can always roll back.

## Quick start

```bash
git clone https://github.com/Lalatenduswain/proxmox-homelab-toolkit.git
cd proxmox-homelab-toolkit
chmod +x homelab-toolkit.sh
sudo ./homelab-toolkit.sh
```

## Requirements

- Proxmox VE 7 or 8 (most features assume `pveversion`, `vzdump`, `qm`, `pct`)
- Root / `sudo`
- `bash` (ships with Proxmox)

## Safety

This script changes system configuration. It is **interactive and conservative** — it asks before each action and backs up files first — but you are responsible for your node. **Review the script** and ensure you have a working backup before running on production.

## 🧰 Part of the Homelab Suite

- 🏠 **Proxmox Homelab Toolkit** — you are here
- ☁️ [RClone Cloud-Backup Suite](https://github.com/Lalatenduswain/rclone-cloud-backup-suite) — verified, scheduled backups to the cloud
- 🛡️ [Linux Server Hardening Kit](https://github.com/Lalatenduswain/linux-server-hardening-kit) — SSH + UFW + Fail2ban baseline with a scorecard

## ❤️ Support

If this saved you time, a **[GitHub Sponsorship](https://github.com/sponsors/Lalatenduswain)** keeps the suite maintained — even $1/month genuinely helps. ⭐ Starring the repo helps others find it too.

## Contributing

Issues and PRs welcome — bug reports, new Proxmox helpers, and doc fixes especially. Please open an issue first for larger features.

## License

[MIT](LICENSE) © Lalatendu Swain
