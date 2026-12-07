#!/usr/bin/env bash
set -eu
case "${1:-}" in -h|--help) echo 'Usage: undo.sh [--restore BACKUP.firewalld]'; exit 0;; --restore) echo "Saved listing is at ${2:?missing backup}; restore zone settings using firewall-cmd, then reload."; exit 0;; '') firewall-cmd --permanent --zone=public --set-target=default 2>/dev/null || true; firewall-cmd --permanent --zone=public --remove-port=22/tcp 2>/dev/null || true; firewall-cmd --reload;; *) echo 'Usage: undo.sh [--restore BACKUP.firewalld]' >&2; exit 2;; esac
