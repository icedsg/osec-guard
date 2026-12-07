#!/bin/sh
set -eu
: "${OSEC_REPORTER_KEY:?set OSEC_REPORTER_KEY to the reporter key}"
export OSEC_BAN_FILE="${OSEC_BAN_FILE:-/var/lib/osec-guard/bans.log}"
export OSEC_REPORT_URL="${OSEC_REPORT_URL:-https://api.tport.cloud/api/bad-ips/report}"
python3 - <<'PY'
import datetime, ipaddress, json, os, sys, urllib.request
try: fh = open(os.environ['OSEC_BAN_FILE'], encoding='utf-8')
except FileNotFoundError: print('ban file not found; nothing to report', file=sys.stderr); raise SystemExit(0)
items = []
for line in fh:
    f = line.split()
    if not f or f[0].startswith('#') or len(f) != 4: continue
    try:
        ipaddress.ip_address(f[1]); attempts = int(f[3]); dt = datetime.datetime.fromisoformat(f[0].replace('Z', '+00:00')).astimezone(datetime.timezone.utc)
        if attempts < 1: raise ValueError
    except ValueError: continue
    stamp = dt.isoformat().replace('+00:00', 'Z')
    items.append({'ip': f[1], 'first_seen': stamp, 'last_seen': stamp, 'attempts': attempts, 'bans': 1, 'services': [f[2]], 'blocked': True})
if not items: print('no valid bans to report'); raise SystemExit(0)
payload = {'sensor': 'osec-guard', 'generated_at': datetime.datetime.now(datetime.timezone.utc).isoformat().replace('+00:00', 'Z'), 'window_days': 30, 'items': items}
req = urllib.request.Request(os.environ['OSEC_REPORT_URL'], data=json.dumps(payload).encode(), headers={'Authorization': 'Bearer ' + os.environ['OSEC_REPORTER_KEY'], 'Content-Type': 'application/json'}, method='POST')
with urllib.request.urlopen(req, timeout=30) as response: print(response.read().decode())
PY
