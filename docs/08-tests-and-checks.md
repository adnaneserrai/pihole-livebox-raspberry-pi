# 8. Tests and checks

## From the Pi

### Network

```bash
ip -4 a show eth0
ping -c 3 192.168.1.1
ping -c 3 1.1.1.1
ping -c 3 google.com
```

| Test | Expected |
|---|---|
| `ip -4 a show eth0` | `192.168.1.48/24` |
| Ping the router | Replies |
| Ping `1.1.1.1` | Replies |
| Ping `google.com` | Replies |

### Pi-hole

```bash
sudo pihole status
sudo ss -ulpn | grep -E ':(53|67)\b'
```

| Test | Expected |
|---|---|
| `pihole status` | `FTL is listening on port 53` and `Pi-hole blocking is enabled` |
| Port 67 | `pihole-FTL` is listening (DHCP) |

### Blocking and resolution

```bash
dig @127.0.0.1 doubleclick.net +short
dig @127.0.0.1 google.com +short
```

| Domain | Expected |
|---|---|
| `doubleclick.net` | `0.0.0.0` |
| `google.com` | A real IP address |

### Upstream DNS and DHCP

```bash
sudo pihole-FTL --config dns.upstreams
sudo pihole-FTL --config dhcp
```

### Lists

```bash
sudo pihole-FTL sqlite3 /etc/pihole/gravity.db "SELECT id, type, address FROM adlist;"
```

Every row must show `type = 0`.

## From a Windows computer

```bash
ipconfig /renew
ipconfig /all
nslookup doubleclick.net
nslookup google.com
```

| Test | Expected |
|---|---|
| `DHCP Server` | `192.168.1.48` |
| `DNS Servers` | `192.168.1.48` |
| `nslookup doubleclick.net` | `Server: pi.hole`, `0.0.0.0` |
| `nslookup google.com` | A real IP address |

Test Pi-hole without changing the network adapter settings:

```bash
nslookup doubleclick.net 192.168.1.48
```

## From a phone

1. Turn Wi-Fi off and on again.
2. Look at the connection details: IP between `.50` and `.150`, DNS `192.168.1.48`.
3. On iPhone, turn off **iCloud Private Relay** for this network.

## In the web interface

`http://192.168.1.48/admin`

| Where | What to look at |
|---|---|
| Dashboard | **Queries Blocked** goes up when you open a site full of ads |
| **Top Clients** | Devices appear after renewing their IP address |
| **Settings**, **DHCP** | **Currently active DHCP leases** fills up |
| **Lists** | The domain total matches `pihole -g` |

## A/B test: with and without Pi-hole

Before testing:

1. Turn off the browser's ad blocker.
2. Turn off the browser VPN (it bypasses DNS).
3. Open a site full of ads in a private window.

| Step | Pi-hole | Expected result |
|---|---|---|
| 1 | Off (router's automatic DNS, or the **Disable Blocking** button) | Lots of ads |
| 2 | On (Pi's DNS) | Fewer ads, empty boxes |

After each DNS change on Windows (command prompt **as administrator**):

```bash
ipconfig /flushdns
```

Reload the page with `Ctrl + F5`.

### Test button in Pi-hole

**Disable Blocking** turns blocking off for a chosen duration (for example 5 minutes).

| State | `nslookup doubleclick.net 192.168.1.48` |
|---|---|
| Blocking on | `0.0.0.0` |
| Blocking off | A real IP address |

## What is not blocked

Pi-hole blocks by **domain name**.
Ads served from the same domain as the site (for example on YouTube) still get through.

## Sample result

After a few hours of use on a single computer:

| Measure | Value |
|---|---|
| Queries | about 5,500 |
| Blocked | about 1,960 (about 36%) |
| Most frequently blocked domains | ad networks and trackers |

## Script

[`scripts/check-pihole.sh`](../scripts/check-pihole.sh) groups the checks run on the Pi.
