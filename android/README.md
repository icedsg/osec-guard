# Android

## Why phones need a different approach

Android does not provide a general inbound firewall for ordinary apps. Without root, a phone cannot install system firewall rules; VPN-based firewall apps can filter traffic through Android's local VPN interface, but they are not the same as a kernel firewall. Use the checklist below for every phone, whether or not you use a firewall app.

## Checklist

- [ ] Install Android system and security updates promptly. Restart after an update if Android asks.
- [ ] Open **Settings → Network & internet → Private DNS** and use a reputable filtering resolver that you trust.
- [ ] Turn Bluetooth, NFC, and Wi-Fi off when not needed. Disable Bluetooth scanning and automatic connection to open or unfamiliar Wi-Fi networks; forget networks you no longer trust.
- [ ] Turn **USB debugging** and **Wireless debugging** off under **Developer options**.
- [ ] Turn **Developer options** off when you do not actively need them.
- [ ] Review app permissions. Remove **Nearby devices** and location access from apps that do not need Bluetooth or nearby-device discovery. Review **Local network** access too where Android exposes it.
- [ ] Keep **Install unknown apps** off for browsers, file managers, and messaging apps unless a specific, trusted installation requires it; turn it off again immediately afterward.
- [ ] Keep **Google Play Protect** on in Google Play's Play Protect settings, and run a scan after installing an app from outside Google Play.

## Firewall apps

No-root firewall apps normally create an Android local VPN and route the phone's traffic through it. They can then allow or block connections by app or destination, but Android can show only one VPN at a time, so a firewall app may conflict with a work VPN, privacy VPN, or always-on VPN. Check the app's privacy policy and permissions, and prefer a well-maintained app whose behavior is understandable. This project makes no promise about any brand or app; test that the firewall still works after reboots, updates, and VPN changes.

## Rooted devices

Root changes the trust model: an app with root can read or alter the whole device. Keep the root manager and Android patched, grant root only to software you trust, and keep a recovery path. The optional [`rooted/iptables.sh`](rooted/iptables.sh) script is for a rooted device with `su` and `iptables`. Read its `check` output first. It allows loopback and established/related traffic, then drops new inbound connections; it does not scan or contact other machines. Do not use it if you need inbound connections to the phone unless you add and review an explicit rule yourself.

## Check you are protected

- [ ] The phone is fully updated and Play Protect reports no problem.
- [ ] Private DNS is set to the resolver you chose, or you have a documented reason not to use it.
- [ ] Unused radios, automatic joins, debugging, unknown-source installs, and unnecessary permissions are off.
- [ ] You know which app owns the active VPN and have confirmed that it is the one you intended to use.
- [ ] Recheck these settings after a major Android update, device reset, or change of VPN app.
