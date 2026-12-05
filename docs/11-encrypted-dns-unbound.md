# 11. Encrypted DNS with Unbound (DoT)

Goal: encrypt the DNS queries between the Pi and Cloudflare.

## What changes

| Without encryption | With DoT |
|---|---|
| Domain names travel in clear text | They are encrypted (port 853) |
| The router and the Internet provider can read them | They only see a connection to Cloudflare |
| An answer can be altered on the way | The server certificate is checked |

## What does not change

| Item | Detail |
|---|---|
| Cloudflare still sees the queries | It remains the resolver |
| The provider still sees the IP addresses you visit | Only DNS is encrypted |
| Ad blocking | Unchanged, done by Pi-hole |
| Malware filtering | Unchanged, done by `1.1.1.2` |

## Diagram

```text
Device -> Pi-hole (port 53) -> Unbound (127.0.0.1:5335) -> DoT (853) -> Cloudflare 1.1.1.2
```

## Why Unbound

| Option | Verdict |
|---|---|
| Unbound as a DoT relay | Light, available in the Debian packages |
| `cloudflared` (DoH) | Its DNS proxy feature is removed or deprecated on Cloudflare's side |
| Unbound in recursive mode only | More private, but not encrypted towards the root servers |

## Installation

Every command is typed **on the Pi** (prompt `user@host:~ $`), not on the PC.

1. Install:

```bash
sudo apt install -y unbound
```

`can't bind socket … port 53` errors can appear right after installing.
Unbound then starts with its default configuration, on Pi-hole's port.
They disappear after step 2.

2. Create the configuration (content: [`config/unbound-dot-cloudflare.conf`](../config/unbound-dot-cloudflare.conf)):

```bash
sudo nano /etc/unbound/unbound.conf.d/dot-cloudflare.conf
sudo systemctl restart unbound
```

3. Test Unbound **alone**, before touching Pi-hole:

```bash
dig @127.0.0.1 -p 5335 google.com
```

Expected: `status: NOERROR` and an IP address.
If it fails, stop there and read:

```bash
sudo journalctl -u unbound --no-pager | tail -n 20
```

4. Point Pi-hole at it:

```bash
sudo pihole-FTL --config dns.upstreams '["127.0.0.1#5335"]'
sudo systemctl restart pihole-FTL
```

5. Check Pi-hole:

```bash
dig @127.0.0.1 google.com
dig @127.0.0.1 doubleclick.net
```

Expected: an IP for Google, `0.0.0.0` with `EDE: 15 (Blocked)` for doubleclick.net.

## Proving it is encrypted

```bash
sudo apt install -y tcpdump
sudo timeout 20 tcpdump -ni eth0 'host 1.1.1.2 or host 1.0.0.2' -c 20 & sleep 2; dig @127.0.0.1 test$RANDOM.wikipedia.org +short; wait
```

| What you see | Meaning |
|---|---|
| `1.1.1.2.853` | Encrypted (DoT) |
| `1.1.1.2.53` | Still in clear text |
| Nothing | The query came from the cache: run it again |

Result obtained here: all traffic to `1.1.1.2` goes through port **853**.

## Starting at boot

```bash
systemctl is-enabled unbound
systemctl is-active unbound
```

Expected: `enabled` and `active`.

## Risk

Pi-hole is also the DHCP server. If DNS breaks, nobody can browse.
That is why Unbound is tested alone (step 3) before changing Pi-hole.

## Rollback

```bash
sudo pihole-FTL --config dns.upstreams '["1.1.1.2","1.0.0.2"]'
sudo systemctl restart pihole-FTL
```
