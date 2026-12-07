#!/usr/bin/env bash
set -eu
dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd); allow=''; blocklist=0; fail2ban=0
while [ "$#" -gt 0 ]; do case "$1" in -h|--help) echo 'Usage: apply.sh [--allow PORT[,PORT...]] [--blocklist] [--fail2ban]'; exit 0;; --allow) allow=${2:?missing ports}; shift 2;; --blocklist) blocklist=1; shift;; --fail2ban) fail2ban=1; shift;; *) echo "Unknown option: $1" >&2; exit 2;; esac; done
command -v firewall-cmd >/dev/null; command -v systemctl >/dev/null
backup_dir=/var/backups/osec-guard; mkdir -p "$backup_dir"; stamp=$(date -u +%Y%m%dT%H%M%SZ); backup="$backup_dir/$stamp.firewalld"; firewall-cmd --list-all-zones >"$backup"
zone=$(firewall-cmd --get-active-zones | awk 'NR==1 {print $1}'); zone=${zone:-public}; firewall-cmd --permanent --zone="$zone" --set-target=DROP; firewall-cmd --permanent --zone="$zone" --add-port=22/tcp
if [ -n "$allow" ]; then IFS=, read -r -a list <<<"$allow"; for port in "${list[@]}"; do case "$port" in ''|*[!0-9]*) echo "Invalid port: $port" >&2; exit 2;; esac; firewall-cmd --permanent --zone="$zone" --add-port="$port/tcp"; done; fi
firewall-cmd --permanent --zone="$zone" --add-rich-rule='rule family="ipv4" service name="ssh" limit value="10/m" accept'
if [ "$blocklist" -eq 1 ]; then command -v curl >/dev/null; mkdir -p /var/lib/osec-guard; curl -fsSL https://api.tport.cloud/api/bad-ips.txt -o /var/lib/osec-guard/bad-ips.txt; firewall-cmd --permanent --new-ipset=osec_guard_block --type=hash:ip --option=family=inet 2>/dev/null || true; while IFS= read -r ip; do case "$ip" in ''|\#*) continue;; esac; firewall-cmd --permanent --ipset=osec_guard_block --add-entry="$ip"; done </var/lib/osec-guard/bad-ips.txt; firewall-cmd --permanent --zone="$zone" --add-rich-rule='rule source ipset="osec_guard_block" drop'; fi
firewall-cmd --reload
if [ "$fail2ban" -eq 1 ]; then dnf install -y fail2ban; install -Dm644 "$dir/fail2ban/jail.local" /etc/fail2ban/jail.local; systemctl enable --now fail2ban; fi
chmod 700 "$dir/undo.sh"; echo "Backup: $backup"; echo "Undo: sudo $dir/undo.sh --restore $backup"
