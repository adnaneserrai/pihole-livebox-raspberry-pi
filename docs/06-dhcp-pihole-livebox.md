# 6. Pi-hole DHCP and the Livebox

## Goal

Send **every** device through Pi-hole without configuring each one.

## The problem with the Livebox

The **Network**, **DHCP** page of the Livebox Fibre has **no field for the DNS server** handed out to devices.
The neighbouring **DNS** tab only gives names to devices on the local network.

| Page | Content | DNS can be changed |
|---|---|---|
| DHCP | Range, static leases | No |
| DNS | Device names | No |

So the router cannot be told to hand out the Pi-hole address as DNS server.

## Options

| Option | Effect | Risk |
|---|---|---|
| DNS set by hand on each device | Always works | Must be done device by device |
| **Pi-hole as DHCP server** | Every device goes through Pi-hole | If the Pi stops, nobody gets an IP address |

Chosen option: **Pi-hole as DHCP server**, with a rollback procedure.

## Golden rule

**Only one DHCP server at a time on the network.**
Two active servers fight over the devices.
During the switchover, keep the overlap as short as possible.

## Consequences to know

| Point | Effect |
|---|---|
| Static leases in the router | No longer applied |
| Device IP addresses | They change (new range) |
| Pi switched off | No IP address for new devices |
| TV box | May misbehave (not tested) |

## Chosen range

| Field | Value |
|---|---|
| Start | `192.168.1.50` |
| End | `192.168.1.150` |
| Router (gateway) | `192.168.1.1` |
| Netmask | automatic |

The range starts at `.50` to **exclude the Pi's IP** (`.48`) and avoid any conflict.
**Never** use `192.168.1.1` as the start of the range: that is the router.

Example values in a tutorial may differ from your network
(another router has another address, for example `192.168.1.254`).

## Safe procedure

![Switchover order: prepare a way back, enable Pi-hole DHCP, disable router DHCP, renew device addresses](images/dhcp-switchover.svg)

### Before

- Keep a **phone** connected to Wi-Fi with the `192.168.1.1` page open.
- Pick a moment when nobody needs the Internet.
- Check that the Pi has a **static IP** (see [SSH and static IP](03-ssh-and-static-ip.md)).
- Turn off the Pi's Wi-Fi: `sudo nmcli radio wifi off`.

### Enable Pi-hole DHCP (command line)

```bash
sudo pihole-FTL --config dhcp.start 192.168.1.50
sudo pihole-FTL --config dhcp.end 192.168.1.150
sudo pihole-FTL --config dhcp.router 192.168.1.1
sudo pihole-FTL --config dhcp.leaseTime 24h
sudo pihole-FTL --config dhcp.active true
sudo systemctl restart pihole-FTL
```

Check that it is listening:

```bash
sudo ss -ulpn | grep ':67'
```

A line with `pihole-FTL` must appear.

### Disable the Livebox DHCP

1. Page `192.168.1.1`, **Advanced settings**, **Network**, **DHCP**.
2. Untick **Enable DHCP server**.
3. **Save**.

### Renew IP addresses

On a Windows computer:

```bash
ipconfig /renew
ipconfig /all
```

Check on the network adapter:

| Line | Expected value |
|---|---|
| IPv4 Address | Between `192.168.1.50` and `192.168.1.150` |
| Default Gateway | `192.168.1.1` |
| DHCP Server | `192.168.1.48` |
| DNS Servers | `192.168.1.48` |

On a phone: turn Wi-Fi off and on again.

In Pi-hole: **Settings**, **DHCP**, **Currently active DHCP leases** should fill up.

## Problems encountered

### 1. Wrong order: no more Internet

The router's DHCP was turned off while Pi-hole's was not active.
Result: `No DHCP leases found`, no IP address handed out, Ethernet without an address.

Symptoms:

- `ipconfig /renew` hangs.
- The browser shows `ERR_ADDRESS_UNREACHABLE` for `192.168.1.1`.
- The Wi-Fi device that still worked was keeping its old lease.

Immediate repair:

- On a device that is still connected (phone), reopen `192.168.1.1` and **tick** the Livebox DHCP again.
- Or give the computer a temporary static IP (see below).

### 2. `ipconfig /release` is useless and risky

`ipconfig /release` removes the computer's IP address. Do not use it for a simple test.
Use `ipconfig /renew` only.

Two commands pasted on one line are rejected:

```text
ipconfig /release ping 192.168.1.1   <- invalid
```

Type commands one by one.

### 3. Wrong network adapter edited

The **Local Area Connection Properties** window belongs to an unplugged WireGuard tunnel.
The relevant adapter here is named **Ethernet 2** (Realtek PCIe GbE).
Check the name in the window title before typing anything.

Temporary static IP to get the Internet back:

| Field | Value |
|---|---|
| IP address | `192.168.1.23` |
| Subnet mask | `255.255.255.0` |
| Default gateway | `192.168.1.1` |
| Preferred DNS | `192.168.1.48` |

![Windows IPv4 settings with a temporary static IP address](images/windows-temporary-ip.png)

Set it back to **automatic** afterwards.

### 4. Pi-hole DHCP did not answer

The service was listening on port 67 and the configuration was correct:

```text
dhcp.active = true
dhcp.start = 192.168.1.50
dhcp.end = 192.168.1.150
dhcp.router = 192.168.1.1
```

But no device received an IP address.

**Likely cause**: the Pi had **two network interfaces on the same subnet**:
Ethernet (`192.168.1.48`) and Wi-Fi (another IP in `192.168.1.x`).
The DHCP server gets confused in that case.

**Fix**:

```bash
sudo nmcli radio wifi off
```

After that, the DHCP log showed the full sequence:

```text
DHCPREQUEST(eth0) 192.168.1.111 ...
DHCPACK(eth0)     192.168.1.111 ...
sent option: dns-server  192.168.1.48
sent option: router      192.168.1.1
```

To diagnose, enable DHCP logging temporarily:

```bash
sudo pihole-FTL --config dhcp.logging true
sudo systemctl restart pihole-FTL
sudo grep -i dhcp /var/log/pihole/pihole.log | tail -n 20
```

Then turn it off (it wears out the SD card):

```bash
sudo pihole-FTL --config dhcp.logging false
sudo systemctl restart pihole-FTL
```

### 5. Lease time

| Duration | Effect |
|---|---|
| 1 h (default value observed) | Many renewals. A device loses Internet less than an hour after the Pi fails. |
| 24 h | More margin in case of failure |

```bash
sudo pihole-FTL --config dhcp.leaseTime 24h
```

## Rollback

On the Livebox (from a device that is still connected):

1. Tick **Enable DHCP server** again.
2. **Save**.

On the Pi:

```bash
sudo pihole-FTL --config dhcp.active false
sudo systemctl restart pihole-FTL
```

## Pinning a device's IP with Pi-hole

IP addresses change during the migration (for example a camera moves from `.16` to `.89`).
If an application reaches the device by its IP, either update the application or reserve an IP.

In the web interface: **Settings**, **Expert** mode, **Static DHCP leases**, one line per device in this format:

```text
AA:BB:CC:DD:EE:FF,192.168.1.16,device-name
```

Choose an IP **outside** the `.50` to `.150` range.

## Notes

- The Pi-hole **IPv6 (SLAAC + RA)** option was left unticked.
- If ads still get through on a device, check IPv6: the router may announce its own DNS over IPv6.
- On mobile, the 4G/5G network bypasses Pi-hole when Wi-Fi is not used.
- On iPhone, **iCloud Private Relay** also bypasses Pi-hole.
