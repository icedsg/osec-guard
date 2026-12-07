#!/usr/bin/env bash
set -eu
allow=''; blocklist=0; fail2ban=0
while [ "$#" -gt 0 ]; do case "$1" in -h|--help) echo 'Usage: check.sh [--allow PORT[,PORT...]] [--blocklist] [--fail2ban]'; exit 0;; --allow) allow=${2:?missing ports}; shift 2;; --blocklist) blocklist=1; shift;; --fail2ban) fail2ban=1; shift;; *) echo "Unknown option: $1" >&2; exit 2;; esac; done
echo 'Read-only check: would inspect firewalld zones, interfaces, and listening services.'
echo 'Would set the public zone target to DROP and preserve loopback and established sessions.'
echo 'Would keep inbound TCP port 22 open and rate-limit new SSH connections.'
[ -z "$allow" ] || echo "Would allow TCP ports: $allow"
[ "$blocklist" -eq 0 ] || echo 'Would load the public bad-IP list into ipset osec_guard_block.'
[ "$fail2ban" -eq 0 ] || echo 'Would install/configure fail2ban sshd and recidive jails.'
