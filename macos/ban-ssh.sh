#!/bin/bash
set -eu
if [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ]; then printf 'Usage: %s\n' "$0"; exit 0; fi
if [ "$(id -u)" -ne 0 ]; then printf '%s\n' 'Run as root.' >&2; exit 1; fi
state_dir=/var/db/osec-guard; mkdir -p "$state_dir"; touch "$state_dir/ban.txt" "$state_dir/bans.log"
log=$(mktemp); trap 'rm -f "$log"' EXIT
log show --last 10m --predicate 'process == "sshd"' 2>/dev/null > "$log" || true
awk '/Failed password|Invalid user|authentication error/ { for (i=1;i<=NF;i++) if ($i == "from" && $(i+1) ~ /^[0-9A-Fa-f:.]+$/) count[$(i+1)]++ } END { for (ip in count) if (count[ip] >= 5) print ip, count[ip] }' "$log" | while read -r ip attempts; do
  if ! grep -Fqx "$ip" "$state_dir/ban.txt"; then
    pfctl -t osec_ban -T add "$ip" >/dev/null; printf '%s\n' "$ip" >> "$state_dir/ban.txt"
    printf '%s %s ssh %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$ip" "$attempts" >> "$state_dir/bans.log"
    printf 'Banned %s after %s failed SSH attempts.\n' "$ip" "$attempts"
  fi
done
