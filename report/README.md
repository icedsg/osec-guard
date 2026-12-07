# report

Send locally recorded bans to the public bad-IP list. Reporting is opt-in: the client sends only the address, time, service, and failed attempt count.

Set `OSEC_REPORTER_KEY` to the reporter key, and optionally `OSEC_BAN_FILE` or `OSEC_REPORT_URL`. The endpoint defaults to `https://api.tport.cloud/api/bad-ips/report`.

Linux/macOS: `OSEC_REPORTER_KEY='tpc_rpt_...' ./osec-report.sh` (default file `/var/lib/osec-guard/bans.log`). Windows: set `OSEC_REPORTER_KEY` then run `osec-report.bat` (default file `%ProgramData%\osec-guard\bans.log`). Both require Python 3 and use [`ban/FORMAT.md`](../ban/FORMAT.md).
