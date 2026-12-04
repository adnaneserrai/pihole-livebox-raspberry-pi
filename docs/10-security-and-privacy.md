# 10. Security and privacy

## Web interface password

The installer prints a random password. Replace it right away:

```bash
sudo pihole setpassword
```

Never publish it: not in a repository, not in a shared screenshot.
If it has been exposed, change it.

## SSH access

- Use a long password, or better, an SSH key.
- Do not open port 22 to the Internet on the router.
- Keep the Pi up to date: `sudo apt update && sudo apt full-upgrade -y`.

## Query logs

Pi-hole records the list of domains requested by each device.

| Option | Benefit | Drawback |
|---|---|---|
| Logging on | **Query Log** shows what is blocked, useful to unblock a site | The SD card wears out faster, browsing history is kept |
| Logging off | Fewer writes, more privacy | **Query Log** is empty: you can no longer see which domain causes trouble |

Turn logging off (this also erases the last 24 h of history):

```bash
sudo pihole logging off
```

Turn it back on while looking for a false positive:

```bash
sudo pihole logging on
```

## Who sees what

| Actor | What it sees |
|---|---|
| Pi-hole | The domains requested by each device on the network (if logging is on) |
| Cloudflare (upstream DNS) | The requested domains, with the router's IP |
| Internet provider | Unencrypted DNS queries, and traffic in general |

Encrypted DNS (DoT/DoH) hides domain names from the Internet provider.
Only a VPN also hides the rest of the traffic.

## What Pi-hole does not do

| Does | Does not |
|---|---|
| Blocks listed ad and tracker domains | Replace an antivirus |
| Blocks known malicious domains (with the "security" DNS) | Block malware downloaded from a clean site |
| Reduces some tracking | Block ads served from the same domain as the site |

## Possible bypasses

- Secure DNS (DoH) enabled in the browser.
- Browser or system VPN.
- Mobile network (4G/5G).
- iCloud Private Relay.
- IPv6 with a DNS announced by the router.

## Availability

The Pi becomes a critical point of the network:

| Situation | Effect |
|---|---|
| Pi off or broken | No DNS, no DHCP: no Internet for new devices |
| Corrupted SD card | Same |

Countermeasures:

- A good quality power supply (5 V / 2.5 A).
- A 24 h DHCP lease to leave some margin.
- A **copy of the SD card** once everything is stable.
- The rollback documented in the [README](../README.md).

## Backup

- Export the configuration: Pi-hole web interface, **Settings**, **Teleporter**, **Backup**.
- Make an image of the SD card once the configuration is stable.

## Personal data in screenshots and repositories

Before sharing a screenshot or a log, remove:

- Displayed passwords.
- MAC addresses.
- Device names that identify people.
- Router identifiers and serial numbers.
- IPv6 prefixes (they identify the connection).
