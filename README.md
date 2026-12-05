# Pi-hole on a Raspberry Pi 3 with a Livebox

An ad and tracker blocker for **the whole home network**.
A Raspberry Pi 3 Model B acts as both DNS server and DHCP server.

This repository documents the complete setup, step by step.
It also lists **every problem encountered** and how it was solved.

**New here? Start with the [tutorial](TUTORIAL.md).**

![Example of a Pi-hole dashboard](docs/images/dashboard-example.png)

*Example dashboard from an older Pi-hole version, not from this setup. This image is not covered by the repository license.*

▶ The dashboard of a current version is shown at
[8:00 in the video](https://www.youtube.com/watch?v=SW60E18m6EM&t=480s) by Fransosiche that this setup is based on.

---

## Final setup

| Item | Value |
|---|---|
| Hardware | Raspberry Pi 3 Model B V1.2, case, 5 V power supply, 16 GB microSD card |
| System | Raspberry Pi OS Lite 64-bit (Debian 13) |
| Software | Pi-hole v6 |
| Router | Orange Livebox Fibre |
| Upstream DNS | Cloudflare "security" (`1.1.1.2` and `1.0.0.2`) |
| DHCP | Handled by Pi-hole (Livebox DHCP is off) |
| Blocklists | 4 lists, about 375,000 unique domains |
| Hardware cost | About €48 (second-hand) |

---

## Network layout

![Network layout: the Pi-hole on the Raspberry Pi hands out IP addresses and answers DNS for every device behind the Livebox](docs/images/network.svg)

A device connects. Pi-hole gives it an IP address, and also gives it its own
address as the DNS server. Every DNS query therefore goes through Pi-hole.

| Query | Pi-hole answer |
|---|---|
| Ad domain | `0.0.0.0` (blocked) |
| Normal domain | Real IP address, obtained through Unbound then Cloudflare (encrypted) |

---

## Contents

| # | Document | Topic |
|---|---|---|
| - | [Tutorial](TUTORIAL.md) | The whole setup, from empty SD card to blocked ads |
| 1 | [Hardware](docs/01-hardware.md) | What to buy, prices, compatibility |
| 2 | [System on the SD card](docs/02-sd-card-system.md) | Raspberry Pi Imager, write errors |
| 3 | [SSH and static IP](docs/03-ssh-and-static-ip.md) | Connecting, reserving an address |
| 4 | [Installing Pi-hole](docs/04-pihole-installation.md) | Installer, first tests |
| 5 | [Choosing the upstream DNS](docs/05-upstream-dns.md) | Cloudflare, AdGuard, Unbound, DoT |
| 6 | [Pi-hole DHCP and the Livebox](docs/06-dhcp-pihole-livebox.md) | Sending the whole network through Pi-hole |
| 7 | [Blocklists](docs/07-blocklists.md) | Adding lists, the list type trap |
| 8 | [Tests and checks](docs/08-tests-and-checks.md) | Proving that everything works |
| 9 | [Troubleshooting](docs/09-troubleshooting.md) | Every problem encountered |
| 10 | [Security and privacy](docs/10-security-and-privacy.md) | Limits, logs, password |
| 11 | [Encrypted DNS with Unbound](docs/11-encrypted-dns-unbound.md) | DoT to Cloudflare, proof with tcpdump |

---

## Quick start

For readers who already know the basics.

1. Write **Raspberry Pi OS Lite 64-bit** with Raspberry Pi Imager. Enable SSH in the settings.
2. Boot the Pi on an **Ethernet cable**. Connect over SSH.
3. Reserve an IP address for the Pi in the router, or set it with `nmcli`.
4. Install Pi-hole:

```bash
sudo apt update && sudo apt full-upgrade -y
curl -sSL https://install.pi-hole.net | bash
```

5. Set the upstream DNS:

```bash
sudo pihole-FTL --config dns.upstreams '["1.1.1.2","1.0.0.2"]'
sudo systemctl restart pihole-FTL
```

6. **Turn off the Pi's Wi-Fi** (two interfaces on the same network disturb DHCP):

```bash
sudo nmcli radio wifi off
```

7. Enable Pi-hole DHCP, then turn off the router's DHCP:

```bash
sudo pihole-FTL --config dhcp.start 192.168.1.50
sudo pihole-FTL --config dhcp.end 192.168.1.150
sudo pihole-FTL --config dhcp.router 192.168.1.1
sudo pihole-FTL --config dhcp.leaseTime 24h
sudo pihole-FTL --config dhcp.active true
sudo systemctl restart pihole-FTL
```

8. Test:

```bash
./scripts/check-pihole.sh 192.168.1.48
```

---

## The five most important traps

| # | Trap | Consequence | Fix |
|---|---|---|---|
| 1 | Faulty SD card | "Verifying write failed" | Test with H2testw, replace the card |
| 2 | No upstream DNS after installation | `REFUSED` + "Not Ready" | `dns.upstreams` is empty: set it |
| 3 | Turning off the router's DHCP before enabling Pi-hole's | Internet is down for everyone | Follow the order, keep a phone connected |
| 4 | Pi on Ethernet **and** Wi-Fi on the same network | DHCP does not answer | Turn off the Pi's Wi-Fi |
| 5 | List added as an **allowlist** | Its domains are allowed instead of blocked | Check `type = 0` in the database |

Details in [Troubleshooting](docs/09-troubleshooting.md).

---

## Scripts

| Script | Purpose |
|---|---|
| [`scripts/check-pihole.sh`](scripts/check-pihole.sh) | Checks the state of Pi-hole (read-only) |
| [`scripts/fix-adlist-type.sh`](scripts/fix-adlist-type.sh) | Turns a list into a blocklist and rebuilds the lists |
| [`config/pihole-settings.sh`](config/pihole-settings.sh) | Re-applies the settings used here |

---

## Rollback

If the whole home loses Internet access:

1. Check that the Pi is powered (solid red LED).
2. Unplug it and plug it back in.
3. Otherwise, **turn the Livebox DHCP back on**: page `192.168.1.1`, **Advanced settings**, **Network**, **DHCP**, tick **Enable DHCP server**, **Save**.
4. Disable Pi-hole DHCP:

```bash
sudo pihole-FTL --config dhcp.active false
sudo systemctl restart pihole-FTL
```

---

## License

[MIT](LICENSE)
