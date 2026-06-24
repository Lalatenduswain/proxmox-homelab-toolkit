#!/usr/bin/env bash
#
# Proxmox Homelab Toolkit — an interactive, menu-driven helper for common
# Proxmox VE day-1 and day-2 tasks: repo setup, updates, backups, hardening,
# and a quick health overview.
#
# Safe by design: every change is confirmed, every edited config is backed up
# first, and nothing destructive runs without an explicit yes.
#
#   sudo ./homelab-toolkit.sh
#
# Author: Lalatendu Swain  ·  https://github.com/Lalatenduswain
# License: MIT
set -euo pipefail

VERSION="1.0.0"
BACKUP_DIR="/var/backups/homelab-toolkit"

c_reset=$'\e[0m'; c_bold=$'\e[1m'; c_green=$'\e[32m'; c_yellow=$'\e[33m'
c_blue=$'\e[34m'; c_red=$'\e[31m'

info()  { printf '%s[*]%s %s\n' "$c_blue"  "$c_reset" "$*"; }
ok()    { printf '%s[+]%s %s\n' "$c_green" "$c_reset" "$*"; }
warn()  { printf '%s[!]%s %s\n' "$c_yellow" "$c_reset" "$*"; }
err()   { printf '%s[x]%s %s\n' "$c_red"   "$c_reset" "$*" >&2; }

confirm() { read -rp "$(printf '%s[?]%s %s [y/N] ' "$c_yellow" "$c_reset" "$1")" a; [[ "${a,,}" == y* ]]; }

require_root() { [[ $EUID -eq 0 ]] || { err "Run as root (sudo)."; exit 1; }; }

is_proxmox() { command -v pveversion >/dev/null 2>&1; }

backup_file() {
  local f="$1"
  [[ -f "$f" ]] || return 0
  mkdir -p "$BACKUP_DIR"
  local dest="$BACKUP_DIR/$(basename "$f").$(date +%Y%m%d%H%M%S).bak"
  cp -a "$f" "$dest"
  ok "Backed up $f -> $dest"
}

# ---- features ---------------------------------------------------------------

configure_repos() {
  info "Configure Proxmox APT repositories (switch to the free no-subscription repo)."
  warn "This disables the enterprise repo and enables pve-no-subscription."
  confirm "Proceed?" || { info "Skipped."; return; }

  local ent="/etc/apt/sources.list.d/pve-enterprise.list"
  if [[ -f "$ent" ]]; then
    backup_file "$ent"
    sed -i 's/^deb/# deb/' "$ent"
    ok "Disabled enterprise repo."
  fi

  local nosub="/etc/apt/sources.list.d/pve-no-subscription.list"
  local codename; codename="$(. /etc/os-release; echo "$VERSION_CODENAME")"
  backup_file "$nosub"
  echo "deb http://download.proxmox.com/debian/pve ${codename} pve-no-subscription" > "$nosub"
  ok "Wrote $nosub (${codename})."
}

update_system() {
  info "Update package lists and upgrade installed packages."
  confirm "Run apt update && apt -y dist-upgrade?" || { info "Skipped."; return; }
  apt-get update && apt-get -y dist-upgrade
  ok "System updated."
}

backup_guests() {
  info "Back up all VMs and LXC containers with vzdump (snapshot mode)."
  local out="${1:-/var/lib/vz/dump}"
  read -rp "Output dir [$out]: " a; out="${a:-$out}"
  mkdir -p "$out"
  confirm "vzdump --all --mode snapshot --compress zstd --dumpdir '$out' ?" || { info "Skipped."; return; }
  vzdump --all --mode snapshot --compress zstd --dumpdir "$out"
  ok "Backups written to $out"
}

hardening_quick() {
  info "Apply safe SSH hardening (key-based logins recommended first!)."
  warn "Make sure you have a working SSH key before disabling password auth."
  local sshd="/etc/ssh/sshd_config"
  backup_file "$sshd"
  if confirm "Disable root password login (PermitRootLogin prohibit-password)?"; then
    sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin prohibit-password/' "$sshd"
    ok "Set PermitRootLogin prohibit-password."
  fi
  if confirm "Restart sshd now?"; then systemctl restart ssh || systemctl restart sshd; ok "sshd restarted."; fi
  info "For full hardening see the companion repo: linux-server-hardening-kit."
}

health() {
  info "Node health overview"
  is_proxmox && pveversion
  echo; echo "${c_bold}Uptime:${c_reset} $(uptime -p)"
  echo "${c_bold}Load:${c_reset}$(cut -d' ' -f1-3 /proc/loadavg | sed 's/^/ /')"
  echo "${c_bold}Memory:${c_reset}"; free -h | sed 's/^/  /'
  echo "${c_bold}Disk:${c_reset}";   df -h --total | tail -1 | sed 's/^/  /'
  if is_proxmox; then
    echo "${c_bold}Running guests:${c_reset}"
    qm list 2>/dev/null | sed 's/^/  /' || true
    pct list 2>/dev/null | sed 's/^/  /' || true
  fi
}

# ---- menu -------------------------------------------------------------------

banner() {
  printf '%s\n' "${c_bold}${c_green}"
  cat <<'EOF'
  ____                                    _   _           _
 |  _ \ _ __ _____  ___ __ ___   _____  _| | | | ___  ___| |
 | |_) | '__/ _ \ \/ / '_ ` _ \ / _ \ \/ / |_| |/ _ \/ __| |
 |  __/| | | (_) >  <| | | | | | (_) >  <|  _  |  __/\__ \_|
 |_|   |_|  \___/_/\_\_| |_| |_|\___/_/\_\_| |_|\___||___(_)
            Proxmox Homelab Toolkit
EOF
  printf '            %sv%s%s\n\n' "$c_reset" "$VERSION" ""
}

menu() {
  banner
  is_proxmox || warn "pveversion not found — some features assume Proxmox VE."
  while true; do
    cat <<EOF

  ${c_bold}1${c_reset}) Configure APT repos (no-subscription)
  ${c_bold}2${c_reset}) Update & upgrade system
  ${c_bold}3${c_reset}) Backup all VMs / LXCs (vzdump)
  ${c_bold}4${c_reset}) SSH hardening quick wins
  ${c_bold}5${c_reset}) Node health overview
  ${c_bold}0${c_reset}) Exit
EOF
    read -rp "Select: " choice
    case "$choice" in
      1) configure_repos ;;
      2) update_system ;;
      3) backup_guests ;;
      4) hardening_quick ;;
      5) health ;;
      0) info "Bye."; exit 0 ;;
      *) warn "Invalid option." ;;
    esac
  done
}

require_root
menu
