#!/usr/bin/env bash
set -eu
allow=''; blocklist=0; fail2ban=0; persist=0
while [ "$#" -gt 0 ]; do case "$1" in -h|--help) echo 'Usage: check.sh [--allow PORT[,PORT...]] [--blocklist] [--fail2ban] [--persist]'; exit 0;; --allow) allow=${2:?missing ports}; shift 2;; --blocklist) blocklist=1; shift;; --fail2ban) fail2ban=1; shift;; --persist) persist=1; shift;; *) echo "Unknown option: $1" >&2; exit 2;; esac; done
echo 'Read-only check: would inspect nftables and listening services.'
echo 'Would keep loopback, established/related traffic, ICMP essentials, and TCP port 22.'
[ -z "$allow" ] || echo "Would allow TCP ports: $allow"
[ "$blocklist" -eq 0 ] || echo 'Would load the public bad-IP list into nftables set osec_guard_block.'
[ "$fail2ban" -eq 0 ] || echo 'Would install/configure fail2ban sshd and recidive jails (pacman -S fail2ban).'
[ "$persist" -eq 0 ] || echo 'Would enable nftables.service after applying the rules.'
echo 'Would create inet osec_guard with inbound drop and SSH rate limiting.'
