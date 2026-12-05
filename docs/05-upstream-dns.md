# 5. Choosing the upstream DNS

## What DNS is for

DNS is the address book of the Internet.
A device asks: "What is the address of `example.com`?" A server answers.

That server sees **the list of sites you visit**. It does not see the content of the pages.

With Pi-hole, the question follows this path:

![DNS flow: Pi-hole answers 0.0.0.0 for listed domains and forwards all other queries to the upstream DNS](images/dns-flow.svg)

## Comparison

| | Cloudflare | AdGuard DNS | Unbound | FDN |
|---|---|---|---|---|
| Who answers | Cloudflare | AdGuard | The Pi itself | French Data Network (non-profit) |
| Who sees the sites | Cloudflare | AdGuard | No single company | FDN |
| Filters ads | No (1.1.1.1 version) | Yes | No | No |
| Speed | Very fast | Fast | Slow the first time, then fast | Average |
| Setup | None | None | Extra configuration | None |
| Addresses | `1.1.1.1`, `1.0.0.1` | `94.140.14.14`, `94.140.15.15` | local | `80.67.169.12`, `80.67.169.40` |

## Cloudflare variants

| IP | Effect |
|---|---|
| `1.1.1.1` | No filtering |
| `1.1.1.2` | Blocks malware |
| `1.1.1.3` | Blocks malware and adult content |

## Choice made

**Cloudflare "security"**: `1.1.1.2` and `1.0.0.2`.

| Reason | Detail |
|---|---|
| Simple | Nothing to install |
| Fast | Answers within a few milliseconds |
| Filtering | Blocks known malicious domains, like Quad9 does |

## Why not AdGuard as upstream

Pi-hole already blocks ads. Adding a DNS that also blocks ads filters twice.
This can block sites for no good reason.

## Why not Quad9

Quad9 announced that it would stop serving users located in France from 24 November 2026,
following a French court ruling. See the [Quad9 announcement](https://quad9.net/news/blog/au-revoir-france/).
None of the three Quad9 entries offered by the installer is used.

## "Security" DNS is not an antivirus

| Situation | Blocked |
|---|---|
| Listed fake bank website (phishing) | Yes |
| Malware downloaded from a known malicious domain | Yes |
| Malware downloaded from a clean site (legitimate host) | No |
| Malware already on the computer | No |
| Malware that contacts an IP address directly | No |

It is one more layer, not complete protection.
The system antivirus, updates and caution remain essential.

## Configuration

On the command line:

```bash
sudo pihole-FTL --config dns.upstreams '["1.1.1.2","1.0.0.2"]'
sudo systemctl restart pihole-FTL
sudo pihole-FTL --config dns.upstreams
```

In the web interface: **Settings**, **DNS**, custom DNS servers section.

## Encrypting queries (DoT / DoH)

Without encryption, the Internet provider sees the domain names you request.

| Without encryption | With DoT or DoH |
|---|---|
| The provider sees the sites | It no longer sees the queries |
| It can block a domain through DNS | Harder |

Pi-hole does not do DoT or DoH to the upstream on its own.
An extra tool is needed on the Pi. Here: **Unbound** as a DoT relay to Cloudflare.
Setup and proof: [Encrypted DNS with Unbound](11-encrypted-dns-unbound.md).

Notes:

- Encryption does not guarantee that blocks are bypassed. The chosen resolver may apply its own.
- Unbound in recursive mode is not encrypted: the provider still sees the queries.
- To also hide visits from the provider, a VPN is needed.

## Ideas for later

- Compare response times in **Settings**, **DNS** after a few days.
