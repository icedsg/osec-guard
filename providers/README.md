# providers

The public list is keyless to read. Refresh it on a schedule appropriate for your firewall; hourly is a useful default. Keep the previous list if a refresh fails.

| Provider or firewall | Integration | Notes |
|---|---|---|
| nftables | Download `https://api.tport.cloud/api/bad-ips.txt`, load addresses into an `osec_guard_block` set | Replace the set atomically |
| ipset | Download the text list and reconcile an `osec_guard_block` hash:ip set | Swap sets after a successful download |
| pfSense / OPNsense | Create a URL Table alias pointing at the text URL | Let the firewall fetch the alias |
| MikroTik | Fetch the text list with a scheduled script and reconcile an `osec-guard` address list | Remove stale entries |
| AWS security groups | Reconcile into a dedicated deny policy | Prefer Network Firewall or WAF for large lists |
| Google Cloud | Reconcile into a dedicated Cloud Armor rule or VPC firewall policy | Keep it separate from hand-maintained rules |
| Cloudflare | Reconcile into a dedicated IP list and rule through the Cloudflare API | Store the token outside scripts with least privilege |

## False positives

Treat the list as reputation evidence, not proof. Inspect `https://api.tport.cloud/api/bad-ips/{ip}` and compare it with your own logs before a long block. Use a local allowlist for trusted scanners, health checks, and shared NAT addresses. Keep temporary blocks short and review list changes before applying them to production. On refresh errors, retain the last successful list rather than replacing it with an empty one.
