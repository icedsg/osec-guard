#!/bin/sh
set -eu

backup=/data/local/tmp/osec-guard-iptables.rules
undo=/data/local/tmp/osec-guard-iptables-undo.sh

usage() { printf '%s\n' "Usage: $0 [check|apply|--undo|-h|--help]"; }
run_root() { su -c "$1"; }

check() {
    printf '%s\n' "Would save current iptables rules to $backup."
    printf '%s\n' "Would allow loopback and established/related inbound traffic."
    printf '%s\n' "Would drop new inbound connections on non-loopback interfaces."
    printf '%s\n' "Would write an undo helper to $undo."
    printf '%s\n' "No rules were changed."
}

apply_rules() {
    run_root "iptables-save > '$backup'"
    run_root "iptables -C INPUT -i lo -j ACCEPT 2>/dev/null || iptables -I INPUT 1 -i lo -j ACCEPT"
    run_root "iptables -C INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT 2>/dev/null || iptables -I INPUT 2 -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT"
    run_root "iptables -C INPUT ! -i lo -m conntrack --ctstate NEW -j DROP 2>/dev/null || iptables -A INPUT ! -i lo -m conntrack --ctstate NEW -j DROP"
    run_root "cat > '$undo' <<'EOF'
#!/system/bin/sh
set -eu
iptables-restore < '$backup'
rm -f '$undo' '$backup'
EOF
chmod 700 '$undo'"
    printf '%s\n' "Applied rooted Android inbound rules; undo is at $undo."
}

undo_rules() {
    run_root "test -f '$backup'"
    run_root "iptables-restore < '$backup'"
    run_root "rm -f '$undo' '$backup'"
    printf '%s\n' "Restored the iptables rules saved by apply."
}

case "${1:-check}" in
    check) check ;;
    apply) apply_rules ;;
    --undo|undo) undo_rules ;;
    -h|--help) usage ;;
    *) usage >&2; exit 2 ;;
esac
