# Alpine firewall and SSH bans

The firewall uses nftables when available and falls back to iptables and
ip6tables. Both keep loopback, established sessions, and SSH port 22 open;
use `--allow 80,443` for extra ports and `--blocklist` for the public list.
Use `--persist` to enable the OpenRC nftables service. The included `ban-ssh.sh`
reads local authentication logs and adds five-failure addresses to the
`osec_guard` set for one hour.

Run the read-only `sudo ./check.sh` first, then `sudo ./apply.sh` with the same
options. Apply saves rules under `/var/backups/osec-guard/` and prints the undo
command. Keep a console session open on a remote machine and confirm SSH before
applying. These scripts are defensive only.
