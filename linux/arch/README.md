# Arch firewall and bans

These scripts use nftables with default-drop inbound policy, preserve loopback
and established sessions, and always keep SSH port 22 open. Optional ports use
`--allow 80,443`; `--blocklist` loads the public bad-IP list. Fail2ban is
installed only with `--fail2ban`.

Run `sudo ./check.sh [--allow PORT[,PORT...]] [--blocklist] [--fail2ban]`, read
the output, then run the same options with `sudo ./apply.sh`. Add `--persist`
to enable `nftables.service` after the rules are applied. Apply saves rules
under `/var/backups/osec-guard/` and writes an undo command. Use `sudo
./undo.sh`, or restore a saved ruleset with `sudo ./undo.sh --restore FILE`.

For a remote machine, keep a second console session open and confirm the SSH
port before applying. These scripts are defensive only.
