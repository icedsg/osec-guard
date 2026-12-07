# iOS and iPadOS

## Why phones need a different approach

iOS and iPadOS do not expose a general inbound firewall for ordinary users or apps. The useful controls are system updates, privacy permissions, network privacy features, and reducing services that are reachable or discoverable. A VPN can filter traffic, but it does not grant an app unrestricted system-firewall control.

## Checklist

- [ ] Install iOS/iPadOS updates promptly under **Settings → General → Software Update**.
- [ ] Install **Rapid Security Responses** when offered. Do not remove one unless you understand why and have a replacement update path.
- [ ] Review **Settings → Privacy & Security → Local Network** and turn access off for apps that do not need to discover devices on your network.
- [ ] Set AirDrop to **Contacts Only** and use **Receiving Off** when it is not needed. If you temporarily choose **Everyone for 10 Minutes**, turn it back afterward.
- [ ] Use a strong, unique **Personal Hotspot** password and turn Personal Hotspot off when it is not needed.
- [ ] Review installed configuration profiles under **Settings → General → VPN & Device Management**. Remove profiles you do not recognize or no longer need, and ask the organization that manages a work device before removing its profile.
- [ ] Review VPN configurations in **Settings → General → VPN & Device Management**. Remove unused or unfamiliar VPNs and verify the provider of the one you keep.

## Lockdown Mode

Lockdown Mode is an intentionally restrictive setting for people who may be targeted by highly sophisticated attacks, such as journalists, activists, public officials, or people facing a specific threat. Most people do not need it for routine phone security; discuss the trade-offs with a trusted security professional if you may be targeted. Enable it under **Settings → Privacy & Security → Lockdown Mode** and understand which apps and sites it affects.

## iCloud privacy features

Review **Settings → [your name] → iCloud → Private Relay** if your iCloud+ plan includes it. Private Relay helps hide your IP address and DNS browsing activity in supported Safari traffic, but it is not a firewall and does not cover every app or connection. Also review **Settings → Privacy & Security → Location Services → System Services → Limit IP Address Tracking** for the Wi-Fi and cellular networks where it is available.

## Check you are protected

- [ ] iOS/iPadOS and Rapid Security Responses are current.
- [ ] Local Network access is limited to apps that need it.
- [ ] AirDrop, Personal Hotspot, VPNs, profiles, and Private Relay settings match your current needs.
- [ ] You know who manages every profile and VPN configuration on the device.
- [ ] Lockdown Mode is enabled if your threat model justifies its compatibility trade-offs.
- [ ] Recheck these settings after an OS update, device transfer, profile change, or new VPN installation.
