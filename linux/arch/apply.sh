#!/usr/bin/env bash
set -eu
dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd); allow=''; blocklist=0; fail2ban=0; persist=0
while [ "$#" -gt 0 ]; do case "$1" in -h|--help) echo 'Usage: apply.sh [--allow PORT[,PORT...]] [--blocklist] [--fail2ban] [--persist]'; exit 0;; --allow) allow=${2:?missing ports}; shift 2;; --blocklist) blocklist=1; shift;; --fail2ban) fail2ban=1; shift;; --persist) persist=1; shift;; *) echo "Unknown option: $1" >&2; exit 2;; esac; done
command -v nft >/dev/null
backup_dir=/var/backups/osec-guard; mkdir -p "$backup_dir"; stamp=$(date -u +%Y%m%dT%H%M%SZ); backup="$backup_dir/$stamp.nft"; nft list ruleset >"$backup"
ports='22'; if [ -n "$allow" ]; then IFS=, read -r -a list <<<"$allow"; for port in "${list[@]}"; do case "$port" in ''|*[!0-9]*) echo "Invalid port: $port" >&2; exit 2;; esac; ports="$ports, $port"; done; fi
block=''; if [ "$blocklist" -eq 1 ]; then command -v curl >/dev/null; mkdir -p /var/lib/osec-guard; curl -fsSL https://api.tport.cloud/api/bad-ips.txt -o /var/lib/osec-guard/bad-ips.txt; block='set osec_guard_block { type ipv4_addr; flags interval; elements = { '; while IFS= read -r ip; do case "$ip" in ''|\#*) continue;; esac; block="$block$ip, "; done </var/lib/osec-guard/bad-ips.txt; block="$block };"; fi
{ echo 'table inet osec_guard {'; [ -z "$block" ] || echo "$block"; printf ' chain input { type filter hook input priority filter; policy drop; iifname "lo" accept; ct state established,related accept; ip protocol icmp accept; ip6 nexthdr icmpv6 accept; '; [ -z "$block" ] || printf 'ip saddr @osec_guard_block drop; '; printf 'tcp dport 22 ct state new limit rate 10/minute burst 10 packets accept; tcp dport {%s} accept; }\n}\n' "$ports"; } | nft -f -
if [ "$fail2ban" -eq 1 ]; then pacman -S --needed --noconfirm fail2ban; install -Dm644 "$dir/fail2ban/jail.local" /etc/fail2ban/jail.local; systemctl enable --now fail2ban; fi
if [ "$persist" -eq 1 ]; then systemctl enable nftables.service; fi
chmod 700 "$dir/undo.sh"; echo "Backup: $backup"; echo "Undo: sudo $dir/undo.sh --restore $backup"
