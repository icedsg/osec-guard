import sys
sys.path.insert(0, 'sniffers')
from osec_sniff import parse_linux_ss, parse_macos_netstat, parse_windows_netstat, detect_alerts

def test_linux_ss():
    rows = parse_linux_ss('ESTAB 0 0 10.0.0.1:22 198.51.100.4:4000\nLISTEN 0 128 0.0.0.0:443 0.0.0.0:*')
    assert rows[0]['local_port'] == 22 and rows[1]['state'] == 'LISTEN'

def test_macos_netstat():
    rows = parse_macos_netstat('tcp4 0 0 10.0.0.1.22 8.8.8.8.4000 ESTABLISHED')
    assert rows[0]['remote_ip'] == '8.8.8.8'

def test_windows_netstat():
    rows = parse_windows_netstat('TCP 10.0.0.1:22 198.51.100.4:4000 ESTABLISHED 1234')
    assert rows[0]['pid'] == '1234'

def test_alerts():
    old = [{'local_port': 22, 'remote_ip': '8.8.8.4', 'state': 'ESTABLISHED'}]
    cur = old + [{'local_port': 443, 'remote_ip': '8.8.8.8', 'state': 'LISTEN'}]
    alerts = detect_alerts(old, cur, [old], bad_ips=['8.8.8.8'])
    assert {a['type'] for a in alerts} == {'NEW_LISTENER', 'BAD_IP'}
