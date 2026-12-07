#!/bin/bash
set -eu
usage() { printf 'Usage: %s [--firewall-off]\n' "$0"; }
firewall_off=0
case "${1:-}" in -h|--help) usage; exit 0;; '') ;; --firewall-off) firewall_off=1;; *) usage >&2; exit 2;; esac
if [ "$(id -u)" -ne 0 ]; then printf '%s\n' 'Run as root.' >&2; exit 1; fi
state_dir=/var/db/osec-guard
backup=$(find "$state_dir" -maxdepth 1 -type f -name 'pf.conf.*' ! -name '*.osec-new' -print | sort | tail -n 1)
if [ -z "$backup" ]; then printf '%s\n' 'No pf.conf backup found.' >&2; exit 1; fi
cp "$backup" /etc/pf.conf; rm -f /etc/pf.anchors/osec-guard; pfctl -f /etc/pf.conf
if [ "$firewall_off" -eq 1 ]; then /usr/libexec/ApplicationFirewall/socketfilterfw --setglobalstate off; fi
printf 'Restored pf.conf from %s.\n' "$backup"
