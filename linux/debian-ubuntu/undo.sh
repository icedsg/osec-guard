#!/usr/bin/env bash
set -eu
case "${1:-}" in -h|--help) echo 'Usage: undo.sh [--restore BACKUP.nft]'; exit 0;; --restore) nft -f "${2:?missing backup}";; '') nft delete table inet osec_guard 2>/dev/null || true;; *) echo 'Usage: undo.sh [--restore BACKUP.nft]' >&2; exit 2;; esac
