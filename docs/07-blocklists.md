# 7. Blocklists

## Lists used

| # | List | Domains | Role |
|---|---|---|---|
| 1 | StevenBlack hosts (default) | 80,609 | Common ads and trackers |
| 2 | `suspicious.txt` | 62,711 | Potentially unwanted sites |
| 3 | `advertising.txt` | 266,097 | Advertising networks |
| 4 | `tracking.txt` | 19,188 | Analytics and telemetry |

Lists 2, 3 and 4 come from a repository of optimised lists (`Pi-hole-Optimized-Blocklists`).

Final result:

```text
Number of gravity domains: 428608 (374606 unique domains)
Number of antigravity domains: 0 (0 unique domains)
```

## Addresses added

```text
https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts
https://media.githubusercontent.com/media/zachlagden/Pi-hole-Optimized-Blocklists/main/lists/suspicious.txt
https://media.githubusercontent.com/media/zachlagden/Pi-hole-Optimized-Blocklists/main/lists/advertising.txt
https://media.githubusercontent.com/media/zachlagden/Pi-hole-Optimized-Blocklists/main/lists/tracking.txt
```

The `media.githubusercontent.com` addresses serve large files stored with Git LFS.
On the GitHub page of a list, the **Raw** button gives the exact address to copy.

## Adding a list

1. Pi-hole web interface, **Lists** menu (**Group Management** group).
2. Paste the address into **Address**.
3. Add a comment (optional).
4. Click **Add blocklist**.
5. Rebuild the lists:

```bash
sudo pihole -g
```

## The trap: list added as an "allowlist"

### Symptom

After adding a list, its details show:

```text
Type: allowlist
```

The output of `pihole -g` confirms it:

```text
Parsed 62711 exact domains and 0 ABP-style domains (allowing, ignored 0 non-domain entries)
Number of gravity domains: 80609 (80609 unique domains)
Number of antigravity domains: 62711 (62711 unique domains)
```

The word `allowing` and a non-zero **antigravity** counter are the signs of the problem.

### Why it is serious

An allowlist **allows** the domains it contains.
An ad list added by mistake as an allowlist would **allow** the ads.
It can even cancel blocks from other lists.

### Check the type of every list

```bash
sudo pihole-FTL sqlite3 /etc/pihole/gravity.db "SELECT id, type, address FROM adlist;"
```

| `type` | Meaning |
|---|---|
| `0` | Blocklist (blocks) |
| `1` | Allowlist (allows) |

### Fix

Replace `N` with the list number (`id`):

```bash
sudo pihole-FTL sqlite3 /etc/pihole/gravity.db "UPDATE adlist SET type = 0 WHERE id = N;"
sudo pihole -g
```

The script [`scripts/fix-adlist-type.sh`](../scripts/fix-adlist-type.sh) does this with safety checks.

### After the fix

```text
Parsed 62711 exact domains and 0 ABP-style domains (blocking, ignored 0 non-domain entries)
Number of gravity domains: 143320 (106136 unique domains)
Number of antigravity domains: 0 (0 unique domains)
```

The word `blocking` and an **antigravity** counter at `0` confirm the fix.

## Memory

The Pi 3 has only 1 GB of RAM.

| Unique domains | Memory used (dashboard) |
|---|---|
| About 80,000 | 24% |
| About 106,000 | 25% |
| About 375,000 | Around 25 to 30% (keep an eye on it) |

To avoid on a Pi 3: lists with several million domains (`all_domains.txt`, `malicious.txt`).

If memory climbs too high, remove the least useful list (here `suspicious.txt`) and run `sudo pihole -g` again.

## False positives

The more lists you add, the more likely a legitimate site gets blocked.
"Suspicious" lists cause more of these than ad lists.

To unblock a domain:

1. Turn logging back on while you search: `sudo pihole logging on`.
2. Open **Query Log** and find the domain shown in red.
3. Click **Allow**.
4. Turn logging off again: `sudo pihole logging off`.

## Where the lists come from

Lists 2, 3 and 4 are maintained by an individual, not by the Pi-hole project.
They were not audited here. Choose them knowingly.
