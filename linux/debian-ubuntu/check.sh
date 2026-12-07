#!/usr/bin/env bash
set -eu
allow=''; blocklist=0; fail2ban=0
while [ "$#" -gt 0 ]; do case "$1" in -h|--help) echo 'Usage: check.sh [--allow PORT[,PORT...]] [--blocklist] [--fail2ban]'; exit 0;; --allow) allow=${2:?missing ports}; shift 2;; --blocklist) blocklist=1; shift;; --fail2ban) fail2ban=1; shift;; *) echo "Unknown option: $1" >&2; exit 2;; esac; done
echo 'Read-only check: would inspect nftables and listening services.'
echo 'Would keep inbound TCP port 22, loopback, established/related, and ICMP essentials.'
[ -z "$allow" ] || echo "Would allow TCP ports: $allow"
[ "$blocklist" -eq 0 ] || echo 'Would load the public bad-IP list into nftables set osec_guard_block.'
[ "$fail2ban" -eq 0 ] || echo 'Would install/configure fail2ban sshd and recidive jails.'
echo 'Would create an inet osec_guard table with inbound drop and SSH rate limiting.'
