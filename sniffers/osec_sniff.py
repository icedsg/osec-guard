#!/usr/bin/env python3
"""Small, read-only connection-table sniffer for Linux, macOS, and Windows."""
import argparse, collections, json, ipaddress, os, platform, subprocess, sys, time, urllib.request

def _ip(value):
    value = value.rsplit('%', 1)[0]
    if value.startswith('[') and ']' in value: value = value[1:value.index(']')]
    if value.count(':') == 1 and value.rsplit(':', 1)[1].isdigit(): value = value.rsplit(':', 1)[0]
    return value

def _row(local, remote, state, pid=''):
    try: port = int(local.rsplit(':', 1)[1])
    except (IndexError, ValueError): return None
    return {'local_port': port, 'remote_ip': _ip(remote), 'state': state.upper(), 'pid': pid}

def parse_linux_ss(text):
    rows = []
    for line in text.splitlines():
        p = line.split()
        if len(p) >= 5:
            item = _row(p[-2], p[-1], p[0])
            if item: rows.append(item)
    return rows

def parse_macos_netstat(text):
    rows = []
    for line in text.splitlines():
        p = line.split()
        if len(p) >= 6 and p[0].lower() in ('tcp4', 'tcp6'):
            local, remote = p[3], p[4]
            if '.' in local: local = local.rsplit('.', 1)[0] + ':' + local.rsplit('.', 1)[1]
            if '.' in remote: remote = remote.rsplit('.', 1)[0] + ':' + remote.rsplit('.', 1)[1]
            item = _row(local, remote, p[5])
            if item: rows.append(item)
    return rows

def parse_windows_netstat(text):
    rows = []
    for line in text.splitlines():
        p = line.split()
        if len(p) >= 4 and p[0].upper() == 'TCP':
            item = _row(p[1], p[2], p[3], p[4] if len(p) > 4 else '')
            if item: rows.append(item)
    return rows

def parse_connections(text, system=None):
    system = (system or platform.system()).lower()
    return parse_windows_netstat(text) if system.startswith('win') else (parse_macos_netstat(text) if system == 'darwin' else parse_linux_ss(text))

def is_public(value):
    try: return not (ipaddress.ip_address(value).is_private or ipaddress.ip_address(value).is_loopback)
    except ValueError: return False

def detect_alerts(previous, current, history=(), burst=20, include_private=False, bad_ips=()):
    old = {(x['local_port'], x['remote_ip'], x['state']) for x in previous}
    new = [x for x in current if (x['local_port'], x['remote_ip'], x['state']) not in old]
    alerts = []
    first_listeners = {x['local_port'] for x in previous if x['state'] == 'LISTEN'}
    for port in {x['local_port'] for x in current if x['state'] == 'LISTEN'} - first_listeners:
        alerts.append({'type':'NEW_LISTENER', 'port':port})
    counts = collections.Counter(x['remote_ip'] for x in new if include_private or is_public(x['remote_ip']))
    for ip, count in counts.items():
        if count > burst: alerts.append({'type':'BURST', 'remote_ip':ip, 'count':count})
    samples = [collections.Counter(x['local_port'] for x in sample) for sample in history]
    mean_count = lambda port: sum(c[port] for c in samples) / len(samples) if samples else 0
    for port, count in collections.Counter(x['local_port'] for x in new).items():
        mean = mean_count(port)
        if count > 10 and count > 3 * mean: alerts.append({'type':'PORT_SPIKE', 'port':port, 'count':count, 'mean':round(mean, 2)})
    bad = {str(x).strip() for x in bad_ips}
    for x in new:
        if x['remote_ip'] in bad and (include_private or is_public(x['remote_ip'])):
            alerts.append({'type':'BAD_IP', 'remote_ip':x['remote_ip'], 'port':x['local_port']})
    return alerts

def command_output():
    system = platform.system()
    command = ['netstat','-ano'] if system == 'Windows' else (['netstat','-anp','tcp'] if system == 'Darwin' else ['ss','-Htn','state','established'])
    return system, subprocess.check_output(command, text=True, stderr=subprocess.DEVNULL)

def emit(alert, args):
    line = json.dumps(alert, sort_keys=True) if args.json else f"{alert['type']}: " + ', '.join(f'{k}={v}' for k,v in alert.items() if k != 'type')
    print(line, flush=True)
    if sys.platform != 'win32':
        subprocess.run(['logger', line], check=False)
        if subprocess.call(['sh','-c','command -v notify-send >/dev/null']) == 0: subprocess.run(['notify-send','osec-guard',line], check=False)
        elif sys.platform == 'darwin': subprocess.run(['osascript','-e',f'display notification {json.dumps(line)} with title "osec-guard"'], check=False)
    if args.webhook:
        request = urllib.request.Request(args.webhook, json.dumps(alert).encode(), {'Content-Type':'application/json'})
        urllib.request.urlopen(request, timeout=10).close()

def main(argv=None):
    p = argparse.ArgumentParser(description='Alert on abnormal incoming connections (read-only).')
    p.add_argument('--interval', type=float, default=10); p.add_argument('--burst', type=int, default=20); p.add_argument('--json', action='store_true'); p.add_argument('--once', action='store_true'); p.add_argument('--include-private', action='store_true'); p.add_argument('--no-blocklist', action='store_true'); p.add_argument('--blocklist-url', default='https://api.tport.cloud/api/bad-ips.txt'); p.add_argument('--webhook'); args = p.parse_args(argv)
    history, previous, sent, bad = [], [], {}, set()
    while True:
        try: system, text = command_output()
        except (OSError, subprocess.SubprocessError) as exc: print(f'osec-sniff: connection table unavailable: {exc}', file=sys.stderr); return 1
        current = parse_connections(text, system)
        if not previous: print(f'osec-sniff: watching {len(current)} connections')
        elif not args.no_blocklist and (not history or int(time.time()) % 3600 < args.interval):
            try: bad = set(urllib.request.urlopen(args.blocklist_url, timeout=10).read().decode().splitlines())
            except (OSError, ValueError): pass
        now = time.time()
        if previous:
            for alert in detect_alerts(previous, current, history[-30:], args.burst, args.include_private, bad):
                key = json.dumps(alert, sort_keys=True)
                if now - sent.get(key, 0) >= 300: emit(alert, args); sent[key] = now
        previous, history = current, (history + [current])[-30:]
        if args.once: print(f'osec-sniff: summary connections={len(current)} listeners={sum(x["state"] == "LISTEN" for x in current)}'); return 0
        time.sleep(args.interval)
    
if __name__ == '__main__': sys.exit(main())
