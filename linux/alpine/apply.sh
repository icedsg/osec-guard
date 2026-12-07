#!/usr/bin/env bash
set -eu
dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd); allow=''; blocklist=0; persist=0
while [ "$#" -gt 0 ]; do case "$1" in -h|--help) echo 'Usage: apply.sh [--allow PORT[,PORT...]] [--blocklist] [--persist]'; exit 0;; --allow) allow=${2:?missing ports}; shift 2;; --blocklist) blocklist=1; shift;; --persist) persist=1; shift;; *) echo "Unknown option: $1" >&2; exit 2;; esac; done
backup_dir=/var/backups/osec-guard; mkdir -p "$backup_dir"; stamp=$(date -u +%Y%m%dT%H%M%SZ)
if command -v nft >/dev/null; then
  backup="$backup_dir/$stamp.nft"; nft list ruleset >"$backup"; ports='22'
  if [ -n "$allow" ]; then IFS=, read -r -a list <<<"$allow"; for port in "${list[@]}"; do case "$port" in ''|*[!0-9]*) echo "Invalid port: $port" >&2; exit 2;; esac; ports="$ports, $port"; done; fi
  block='set osec_guard_block { type ipv4_addr; flags interval; elements = { }; }'; if [ "$blocklist" -eq 1 ]; then command -v curl >/dev/null; mkdir -p /var/lib/osec-guard; curl -fsSL https://api.tport.cloud/api/bad-ips.txt -o /var/lib/osec-guard/bad-ips.txt; block='set osec_guard_block { type ipv4_addr; flags interval; elements = { '; while IFS= read -r ip; do case "$ip" in ''|\#*) continue;; esac; block="$block$ip, "; done </var/lib/osec-guard/bad-ips.txt; block="$block };"; fi
  { echo 'table inet osec_guard {'; echo "$block"; printf ' chain input { type filter hook input priority filter; policy drop; iifname "lo" accept; ct state established,related accept; ip protocol icmp accept; ip6 nexthdr icmpv6 accept; ip saddr @osec_guard_block drop; '; printf 'tcp dport 22 ct state new limit rate 10/minute burst 10 packets accept; tcp dport {%s} accept; }\n}\n' "$ports"; } | nft -f -
  [ "$persist" -eq 0 ] || rc-update add nftables default
else
  command -v iptables >/dev/null; command -v ip6tables >/dev/null; backup="$backup_dir/$stamp.iptables"; iptables-save >"$backup"; ip6tables-save >"$backup.ip6"
  iptables -N osec_guard 2>/dev/null || true; iptables -F osec_guard; iptables -A osec_guard -i lo -j ACCEPT; iptables -A osec_guard -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT; iptables -A osec_guard -p tcp --dport 22 -m limit --limit 10/minute --limit-burst 10 -j ACCEPT
  if [ -n "$allow" ]; then IFS=, read -r -a list <<<"$allow"; for port in "${list[@]}"; do case "$port" in ''|*[!0-9]*) echo "Invalid port: $port" >&2; exit 2;; esac; iptables -A osec_guard -p tcp --dport "$port" -j ACCEPT; done; fi
  if [ "$blocklist" -eq 1 ]; then command -v curl >/dev/null; mkdir -p /var/lib/osec-guard; curl -fsSL https://api.tport.cloud/api/bad-ips.txt -o /var/lib/osec-guard/bad-ips.txt; while IFS= read -r ip; do case "$ip" in ''|\#*) continue;; esac; iptables -I osec_guard 1 -s "$ip" -j DROP; done </var/lib/osec-guard/bad-ips.txt; fi
  iptables -A osec_guard -j DROP; iptables -C INPUT -j osec_guard 2>/dev/null || iptables -I INPUT 1 -j osec_guard
  ip6tables -N osec_guard 2>/dev/null || true; ip6tables -F osec_guard; ip6tables -A osec_guard -i lo -j ACCEPT; ip6tables -A osec_guard -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT; ip6tables -A osec_guard -p tcp --dport 22 -m limit --limit 10/minute --limit-burst 10 -j ACCEPT; ip6tables -A osec_guard -j DROP; ip6tables -C INPUT -j osec_guard 2>/dev/null || ip6tables -I INPUT 1 -j osec_guard
fi
chmod 700 "$dir/undo.sh"; echo "Backup: $backup"; echo "Undo: sudo $dir/undo.sh"
