# Ban log format

One ban per line, with four whitespace-separated fields:

```text
<iso time> <ip> <service> <attempts>
```

Example: `2026-12-07T03:28:35Z 203.0.113.7 ssh 12`

The timestamp must be ISO-8601 UTC, the address IPv4 or IPv6, `service` a short label without whitespace, and `attempts` a positive integer. Blank lines and lines beginning with `#` are ignored. Invalid lines are skipped by the report clients.
