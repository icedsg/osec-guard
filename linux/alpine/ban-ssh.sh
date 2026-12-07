#!/usr/bin/env bash
set -eu
case "${1:-}" in -h|--help) echo 'Usage: ban-ssh.sh'; exit 0;; esac
log=${OSECGUARD_LOG:-}; [ -n "$log" ] || { [ -r /var/log/messages ] && log=/var/log/messages || log=/var/log/auth.log; }
state=/var/lib/osec-guard; mkdir -p "$state"; bans="$state/bans.log"; tmp="$state/ssh-failures.$$"; trap 'rm -f "$tmp"' EXIT
awk '/Failed password|Invalid user/ {print}' "$log" >"$tmp"
while read -r ip attempts; do
  case "$ip" in ''|*[!0-9.]*) continue;; esac
  [ "$attempts" -ge 5 ] || continue
  if command -v nft >/dev/null; then nft add element inet osec_guard osec_guard_block "{ $ip timeout 1h }" 2>/dev/null || true; else iptables -I osec_guard 1 -s "$ip" -j DROP 2>/dev/null || true; fi
  printf '%s %s ssh %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$ip" "$attempts" >>"$bans"
done < <(awk '{for (i=1;i<=NF;i++) if ($i ~ /^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$/) count[$i]++} END {for (ip in count) print ip, count[ip]}' "$tmp")
