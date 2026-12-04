# 4. Installing Pi-hole

## Updating the system

```bash
sudo apt update && sudo apt full-upgrade -y
sudo reboot
```

After the reboot, check the Pi's Internet access:

```bash
ping -c 3 1.1.1.1
```

## Test tools

```bash
sudo apt install -y dnsutils curl
```

`dnsutils` provides `dig`. It is not installed by default.

## Installer

```bash
curl -sSL https://install.pi-hole.net | bash
```

### Answers given

| Question | Answer |
|---|---|
| Information screens | Enter |
| Network interface | `eth0` (the cable) |
| Static IP | Continue (already reserved in the router) |
| Upstream DNS | `Cloudflare (DNSSEC)` (changed afterwards) |
| Blocklists | Default list |
| Web admin interface | Yes |
| Web server (`lighttpd`) | Yes |
| Query logging | Yes |

### To avoid in the DNS list

![Pi-hole installer: upstream DNS provider selection](images/installer-upstream-dns.png)

The three **Quad9** entries (filtered, unfiltered, ECS).
Quad9 has withdrawn its service from users in France.
See [Upstream DNS](05-upstream-dns.md).

## Web interface password

The installer prints a random password at the end.
Write it down, then replace it with your own:

```bash
sudo pihole setpassword
```

> Never publish or share the password printed by the installer.

## Web interface

`http://PI_IP/admin`, for example `http://192.168.1.48/admin`.

## Basic checks

```bash
sudo pihole status
dig @127.0.0.1 doubleclick.net +short
dig @127.0.0.1 google.com +short
```

| Command | Expected result |
|---|---|
| `pihole status` | `Pi-hole blocking is enabled` |
| `doubleclick.net` | `0.0.0.0` (blocked) |
| `google.com` | A real IP address |

## Problem encountered: `REFUSED` with `EDE 14 (Not Ready)`

Right after the installation, `dig @127.0.0.1 google.com` returned nothing.

```text
;; ->>HEADER<<- opcode: QUERY, status: REFUSED
; EDE: 14 (Not Ready)
```

Blocked domains answered `0.0.0.0`, but normal domains failed.
The cause was a missing upstream DNS:

```bash
sudo pihole-FTL --config dns.upstreams
```

The result was `[]`.

### Fix

```bash
sudo pihole-FTL --config dns.upstreams '["1.1.1.2","1.0.0.2"]'
sudo systemctl restart pihole-FTL
dig @127.0.0.1 google.com +short
```

A real IP address appears. Solved.

## Harmless warning

```text
Warning: /etc/pihole/pihole.toml exists but cannot be read (Permission denied).
```

This warning appears when `pihole status` runs without `sudo`.
Use `sudo pihole status` to get rid of it.

## Updating Pi-hole

```bash
sudo pihole -up
```
