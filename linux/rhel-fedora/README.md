# RHEL/Fedora firewall and bans

These scripts use firewalld with a default-drop public zone, preserve loopback
and established sessions, and always keep SSH port 22 open. Optional ports use
`--allow 80,443`; `--blocklist` loads the public bad-IP list. Fail2ban is
installed only with `--fail2ban`.

Run `sudo ./check.sh [--allow PORT[,PORT...]] [--blocklist] [--fail2ban]`, read
the output, then run the same options with `sudo ./apply.sh`. Apply saves all
zones under `/var/backups/osec-guard/` and writes an undo script. Use
`sudo ./undo.sh`, or `sudo ./undo.sh --restore FILE` for a saved listing.

For a remote machine, keep a second console session open and confirm the SSH
port before applying. These scripts are defensive only.
