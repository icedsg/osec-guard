# Connection sniffers

`osec_sniff.py` reads the local connection table; it does not capture packets or
contact other machines. It alerts on a new listener, a burst from one public
address, a port spike against the last 30 samples, or a public address in the
optional bad-IP list. Loopback and private addresses are ignored for burst and
bad-IP alerts unless `--include-private` is supplied.

```text
python3 osec_sniff.py --interval 10
python3 osec_sniff.py --once --no-blocklist --json
osec-sniff.bat --interval 10
```

Options include `--burst N`, `--blocklist-url URL`, `--no-blocklist`,
`--webhook URL`, `--json`, and `--include-private`. The same alert is rate
limited to five minutes. Output is stdout, plus syslog and an available desktop
notification on Linux/macOS; a webhook receives JSON. Windows uses `netstat -ano`
and the batch file runs `py -3` (install Python 3 and keep it on PATH).

For a long-running service, run as an unprivileged user. A minimal systemd unit:

```ini
[Service]
ExecStart=/usr/bin/python3 /opt/osec-guard/sniffers/osec_sniff.py --interval 10
Restart=on-failure
```

A launchd plist uses the same command in `ProgramArguments`, with
`RunAtLoad=true` and `KeepAlive=true`; place it in `~/Library/LaunchAgents` and
load it with `launchctl load`. Review the command and webhook before enabling it.

Example JSON alerts:

```json
{"type": "NEW_LISTENER", "port": 8443}
{"type": "BURST", "remote_ip": "198.51.100.4", "count": 21}
{"type": "PORT_SPIKE", "port": 22, "count": 12, "mean": 2.4}
{"type": "BAD_IP", "remote_ip": "198.51.100.4", "port": 22}
```
