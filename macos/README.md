# macOS

Reversible macOS 13+ baseline: Application Firewall with stealth mode and a pf `osec_ban` table.

```sh
sudo ./check.sh
sudo ./apply.sh [--blocklist]
sudo ./undo.sh [--firewall-off]
sudo ./ban-ssh.sh
```

`check.sh` is read-only. `apply.sh` backs up `/etc/pf.conf`, writes an undo helper, and optionally loads the public bad-IP list. `undo.sh` restores the latest backup and leaves the Application Firewall on unless `--firewall-off` is used. Install the plist as a root LaunchDaemon to run the SSH ban check every 300 seconds. Review changes and keep console access before applying.
