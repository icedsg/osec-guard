#!/bin/bash
set -eu
if [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ]; then printf 'Usage: %s\n' "$0"; exit 0; fi
printf '%s\n' 'Application Firewall:'
/usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate --getstealthmode --getblockall
printf '%s\n' 'Packet Filter:'
if [ "$(id -u)" -eq 0 ]; then pfctl -s info; else printf '%s\n' 'pfctl -s info requires root; rerun with sudo for pf status.'; fi
printf '%s\n' 'Listening TCP sockets:'
lsof -nP -iTCP -sTCP:LISTEN || true
