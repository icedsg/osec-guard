#!/bin/bash
set -eu
usage() { printf 'Usage: %s [--blocklist]\n' "$0"; }
blocklist=0
case "${1:-}" in -h|--help) usage; exit 0;; '') ;; --blocklist) blocklist=1;; *) usage >&2; exit 2;; esac
if [ "$(id -u)" -ne 0 ]; then printf '%s\n' 'Run as root.' >&2; exit 1; fi
state_dir=/var/db/osec-guard; anchor=/etc/pf.anchors/osec-guard
script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
mkdir -p "$state_dir" /etc/pf.anchors
timestamp=$(date -u +%Y%m%dT%H%M%SZ); backup="$state_dir/pf.conf.$timestamp"
cp /etc/pf.conf "$backup"
if ! grep -q 'osec-guard-anchor' /etc/pf.conf; then
  cp /etc/pf.conf "$state_dir/pf.conf.osec-new"
  printf '\nanchor "osec-guard"\nload anchor "osec-guard" from "/etc/pf.anchors/osec-guard" # osec-guard-anchor\n' >> "$state_dir/pf.conf.osec-new"
  cp "$state_dir/pf.conf.osec-new" /etc/pf.conf; rm -f "$state_dir/pf.conf.osec-new"
fi
touch "$state_dir/ban.txt"
if [ "$blocklist" -eq 1 ]; then
  curl -fsSL --max-time 30 https://api.tport.cloud/api/bad-ips.txt -o "$state_dir/bad-ips.txt"
  awk 'NF && $1 !~ /^#/ {print $1}' "$state_dir/bad-ips.txt" | while IFS= read -r ip; do pfctl -t osec_ban -T add "$ip" >/dev/null 2>&1 || true; done
fi
printf '%s\n' 'table <osec_ban> persist file "/var/db/osec-guard/ban.txt"' 'block in from <osec_ban>' > "$anchor"
chmod 600 "$anchor" "$state_dir/ban.txt"
cp "$script_dir/undo.sh" "$state_dir/undo.sh"
chmod 700 "$state_dir/undo.sh"
/usr/libexec/ApplicationFirewall/socketfilterfw --setglobalstate on
/usr/libexec/ApplicationFirewall/socketfilterfw --setstealthmode on
pfctl -f /etc/pf.conf; pfctl -e >/dev/null 2>&1 || true
printf 'Applied macOS firewall baseline; backup: %s\n' "$backup"
