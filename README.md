# osec-guard

Free, open source scripts and commands that protect a machine from the usual network attacks: a firewall
baseline, brute-force banning, a small sniffer that alerts on abnormal incoming connections, and a way to share the
addresses that attacked you with a public bad-IP list that any firewall can read.

Sponsored by [osec.one](https://osec.one). MIT licensed. Every script is plain text you can read before you run it.

> Status: early. The layout and the plan are here; scripts land folder by folder. The table below shows what is
> ready.

## Contents

- [What it protects against](#what-it-protects-against)
- [Quick start](#quick-start)
- [Folders by OS and flavor](#folders-by-os-and-flavor)
- [Firewall baseline](#firewall-baseline)
- [Brute-force banning](#brute-force-banning)
- [Sniffer alerts for abnormal incoming traffic](#sniffer-alerts-for-abnormal-incoming-traffic)
- [Report bad IPs to the shared list](#report-bad-ips-to-the-shared-list)
- [For firewall providers: use the list](#for-firewall-providers-use-the-list)
- [Phones: Android and iOS](#phones-android-and-ios)
- [Safety: read before you run](#safety-read-before-you-run)
- [Contributing](#contributing)
- [License](#license)

## What it protects against

| Attack | What osec-guard does |
|---|---|
| Port scans | Default-deny inbound firewall; only the ports you list stay open |
| SSH / RDP / database password guessing | Bans the address after repeated failures, for a time that grows on repeat |
| Floods of new connections | Rate limits new inbound connections per address |
| Known attacking addresses | Optional block of the public bad-IP list, refreshed on a timer |
| Unexpected listeners | Sniffer alert when something starts accepting connections on a new port |
| Abnormal inbound spikes | Sniffer alert when one address or one port gets far more new connections than usual |

## Quick start

1. Open the folder for your system below and read its README.
2. Run the check script first: it only reads and prints what it would change.
3. Run the apply script with the ports you need open. Every apply script writes an undo script next to it.

## Folders by OS and flavor

| Folder | Systems | Firewall used | Ban tool | Status |
|---|---|---|---|---|
| [linux/debian-ubuntu](linux/debian-ubuntu) | Debian, Ubuntu, Mint, Raspberry Pi OS | nftables (ufw optional) | fail2ban | planned |
| [linux/rhel-fedora](linux/rhel-fedora) | RHEL, Rocky, Alma, Fedora, CentOS Stream, Amazon Linux | firewalld | fail2ban | planned |
| [linux/arch](linux/arch) | Arch, Manjaro, EndeavourOS | nftables | fail2ban | planned |
| [linux/alpine](linux/alpine) | Alpine (containers, small VMs) | nftables / iptables | fail2ban or the included ban script | planned |
| [windows](windows) | Windows 10, 11, Server 2019+ | Windows Defender Firewall (netsh) | included ban script (event log 4625) | planned |
| [macos](macos) | macOS 13+ | Application Firewall + pf | included ban script (pf table) | planned |
| [android](android) | Android 10+ | settings checklist; rooted: iptables | n/a | planned |
| [ios](ios) | iOS / iPadOS 16+ | settings checklist | n/a | planned |
| [sniffers](sniffers) | Linux, macOS, Windows | reads connection tables, no packet capture needed | n/a | planned |
| [ban](ban) | all desktop and server systems | shared ban list format | n/a | planned |
| [report](report) | all desktop and server systems | n/a | sends your bans to the shared list | planned |
| [providers](providers) | firewalls, routers, WAFs, cloud security groups | reads the shared list | n/a | planned |

## Firewall baseline

Each OS folder has the same three steps:

- `check`: lists open ports, listening programs and the current firewall rules. Changes nothing.
- `apply`: default deny inbound, allow outbound, allow established traffic, open only the ports you pass in, rate
  limit new connections to SSH/RDP. Keeps your current session open.
- `undo`: puts back the rules saved by `apply`.

## Brute-force banning

- Linux: fail2ban jails for sshd and common services, with longer bans on repeat offenders.
- Windows: a scheduled script reads failed sign-ins (event 4625) and blocks the address in Windows Defender Firewall.
- macOS: a launchd job reads failed SSH sign-ins and adds the address to a pf table.
- Every ban is written to one local file in the [ban](ban) format, so the reporter can share it.

## Sniffer alerts for abnormal incoming traffic

The sniffers in [sniffers](sniffers) read the system's own connection table on a timer (`ss`, `netstat`,
`Get-NetTCPConnection`) and keep a short baseline. They alert when:

- a new port starts listening;
- one address opens many new connections in a short time;
- a port gets far more new connections than its usual rate;
- an address already on the shared bad-IP list connects.

Alerts go to the desktop notification, the system log, or a webhook you set. No packets are stored.

## Report bad IPs to the shared list

[tport.cloud](https://tport.cloud/current_bad_ips) publishes a public list of addresses caught attacking. Each report
says only roughly where it came from (for example "a PC in India" or "a server in Hyderabad"), never the machine's
name or address. The [report](report) folder will hold a small client that sends your local bans to the list with a
free reporter key. Reporting is opt-in and sends only the attacking address, the time window, the service and the
number of failed attempts.

## For firewall providers: use the list

The list can be read without a key:

| Format | URL |
|---|---|
| JSON | `https://api.tport.cloud/api/bad-ips` |
| Plain text, one address per line | `https://api.tport.cloud/api/bad-ips.txt` |
| CSV | `https://api.tport.cloud/api/bad-ips.csv` |
| One address | `https://api.tport.cloud/api/bad-ips/{ip}` |
| Totals | `https://api.tport.cloud/api/bad-ips/stats` |
| MCP (JSON-RPC) | `POST https://api.tport.cloud/mcp/bad-ips` |

The [providers](providers) folder will show how to load the list into common firewalls (nftables sets, ipset,
pfSense/OPNsense URL tables, MikroTik address lists, cloud security groups, WAF IP lists), how often to refresh, and
how to handle false positives.

## Phones: Android and iOS

Phones don't allow a custom inbound firewall without root or a VPN-based app, so these folders are settings
checklists: turn off services you don't use, check app network permissions, use private DNS, and keep the system up
to date. Rooted Android gets an optional iptables script.

## Safety: read before you run

- Run `check` first and read what `apply` will change.
- Keep a second session open when changing a remote server's firewall, and know how to reach its console.
- Scripts only block and alert. Nothing here scans or attacks other machines.

## Contributing

Issues and pull requests are welcome. One script per change, tested on the system it targets, with its `check` and
`undo`.

## License

MIT. See [LICENSE](LICENSE).
