# Tutorial: block ads for your whole home with Pi-hole

By the end, every device on your network gets ads and trackers blocked,
with nothing to install on the devices themselves.

This tutorial follows my own setup, based on the video
[I installed an ad blocker for the whole house](https://www.youtube.com/watch?v=SW60E18m6EM)
by Fransosiche. I adapted it to an Orange Livebox and added the problems I ran into.

![Network layout: the Pi-hole on the Raspberry Pi hands out IP addresses and answers DNS for every device behind the Livebox](docs/images/network.svg)

## Before you start

You need:

- a Raspberry Pi 3 (or newer) with a 5 V / 2.5 A power supply;
- a 16 GB or larger microSD card and a card reader;
- an Ethernet cable;
- a computer, and a phone to keep a way back into the router.

Addresses used below. **Yours may differ**: check them on your router.

| Role | Address |
|---|---|
| Router (Livebox) | `192.168.1.1` |
| Raspberry Pi | `192.168.1.48` |
| DHCP range served by Pi-hole | `192.168.1.50` to `192.168.1.150` |

---

## Step 1: Write the system to the SD card

▶ [In the video at 2:28](https://www.youtube.com/watch?v=SW60E18m6EM&t=148s)

1. Install [Raspberry Pi Imager](https://www.raspberrypi.com/software/).
2. Choose **Raspberry Pi 3**, then **Raspberry Pi OS Lite (64-bit)**, then your card.
3. In the settings, set the hostname (`adsblocker`), a user with a password, and **enable SSH**.
4. Write the card.

**Expected result:** Imager reports success and Windows shows a volume named `bootfs`.

Write error? See [System on the SD card](docs/02-sd-card-system.md).

## Step 2: Boot and connect

▶ [In the video at 3:16](https://www.youtube.com/watch?v=SW60E18m6EM&t=196s)

1. Insert the card, plug the Pi into the router with the Ethernet cable, then power it.
2. Wait 2 to 3 minutes.
3. From your computer:

```bash
ssh user@adsblocker.local
```

**Expected result:** a prompt on the Pi.

If the name does not resolve, use the IP shown by your router.
See [SSH and static IP](docs/03-ssh-and-static-ip.md).

## Step 3: Give the Pi a fixed address

▶ [In the video at 3:53](https://www.youtube.com/watch?v=SW60E18m6EM&t=233s) (the video sets the address on the Pi itself; I reserved it in the router)

On the Livebox: **Advanced settings**, **Network**, **DHCP**, **Static DHCP leases**, **Add**.
Use the MAC address of the Pi's **Ethernet** interface and the IP `192.168.1.48`. Save, then reboot the Pi:

```bash
sudo reboot
```

**Expected result:**

```bash
ip -4 a show eth0
```

shows `192.168.1.48/24`.

## Step 4: Update and install Pi-hole

▶ [In the video at 6:23](https://www.youtube.com/watch?v=SW60E18m6EM&t=383s) · [the dashboard at 8:00](https://www.youtube.com/watch?v=SW60E18m6EM&t=480s)

```bash
sudo apt update && sudo apt full-upgrade -y
sudo apt install -y dnsutils curl git
curl -sSL https://install.pi-hole.net | bash
```

In the installer, pick the `eth0` interface and keep the default blocklist.
At the upstream DNS screen, pick **Cloudflare (DNSSEC)**, not one of the Quad9 entries:

![Pi-hole installer: upstream DNS provider selection](docs/images/installer-upstream-dns.png)

Then set your own admin password:

```bash
sudo pihole setpassword
```

**Expected result:** the web interface opens at `http://192.168.1.48/admin`.

More detail in [Installing Pi-hole](docs/04-pihole-installation.md).

## Step 5: Set the upstream DNS

```bash
sudo pihole-FTL --config dns.upstreams '["1.1.1.2","1.0.0.2"]'
sudo systemctl restart pihole-FTL
dig @127.0.0.1 google.com +short
dig @127.0.0.1 doubleclick.net +short
```

**Expected result:** a real IP address for `google.com`, and `0.0.0.0` for `doubleclick.net`.

![DNS flow: Pi-hole answers 0.0.0.0 for listed domains and forwards all other queries to the upstream DNS](docs/images/dns-flow.svg)

Why Cloudflare? See [Choosing the upstream DNS](docs/05-upstream-dns.md).

## Step 6: Test from one computer

▶ [In the video at 8:17](https://www.youtube.com/watch?v=SW60E18m6EM&t=497s)

Without changing anything on your network yet:

```bash
nslookup doubleclick.net 192.168.1.48
```

**Expected result:** `0.0.0.0`.

To browse through Pi-hole from this computer only, set it as the preferred DNS server
in the adapter's IPv4 settings, and set it back to automatic after the test:

![Windows IPv4 settings with 192.168.1.48 as preferred DNS server](docs/images/windows-dns-setting.png)

## Step 7: Switch the whole network to Pi-hole

▶ [In the video at 10:11](https://www.youtube.com/watch?v=SW60E18m6EM&t=611s). The video turns off the router DHCP first.
I enable Pi-hole DHCP first and turn off the router's right after, so the network is never left without a DHCP server.

The Livebox cannot hand out another DNS server, so Pi-hole takes over DHCP.

![Switchover order: prepare a way back, enable Pi-hole DHCP, disable router DHCP, renew device addresses](docs/images/dhcp-switchover.svg)

> **Keep a phone connected to Wi-Fi with the `192.168.1.1` page open.**
> It is your way back if something goes wrong.

1. Turn off the Pi's Wi-Fi (make sure your SSH session goes through Ethernet):

```bash
sudo nmcli radio wifi off
```

2. Enable Pi-hole DHCP:

```bash
sudo pihole-FTL --config dhcp.start 192.168.1.50
sudo pihole-FTL --config dhcp.end 192.168.1.150
sudo pihole-FTL --config dhcp.router 192.168.1.1
sudo pihole-FTL --config dhcp.leaseTime 24h
sudo pihole-FTL --config dhcp.active true
sudo systemctl restart pihole-FTL
sudo ss -ulpn | grep ':67'
```

   In the web interface, **Settings**, **DHCP** shows the same values:

![Pi-hole DHCP settings: server enabled, range and router address](docs/images/pihole-dhcp-settings.png)

3. Only once a `pihole-FTL` line appears, turn off the Livebox DHCP:
   **Advanced settings**, **Network**, **DHCP**, untick **Enable DHCP server**, **Save**.

4. Renew the address of your devices. On Windows:

```bash
ipconfig /renew
ipconfig /all
```

On a phone, turn Wi-Fi off and on again.

**Expected result:** `DHCP Server` and `DNS Servers` both show `192.168.1.48`.

Something wrong? See [Pi-hole DHCP and the Livebox](docs/06-dhcp-pihole-livebox.md).

## Step 8: Add more blocklists (optional)

▶ [In the video at 12:59](https://www.youtube.com/watch?v=SW60E18m6EM&t=779s)

In the web interface, open **Lists**, paste a list address, click **Add blocklist**, then run:

```bash
sudo pihole -g
```

**Expected result:** the output says `blocking`, and `antigravity domains: 0`.

The addresses used here are in [Blocklists](docs/07-blocklists.md).

## Step 9: Check everything

On the Pi:

```bash
git clone https://github.com/adnaneserrai/pihole-livebox-raspberry-pi.git
cd pihole-livebox-raspberry-pi
./scripts/check-pihole.sh 192.168.1.48
```

**Expected result:** `Everything is fine.`

In the web interface, the dashboard counters go up as you browse.

## Step 10: Finish properly

▶ [In the video at 14:03](https://www.youtube.com/watch?v=SW60E18m6EM&t=843s)

- Keep the Pi up to date and do not expose it to the Internet.
- Decide whether to keep query logs: `sudo pihole logging off`.
- Export your settings: **Settings**, **Teleporter**, **Backup**.

See [Security and privacy](docs/10-security-and-privacy.md).

---

## Going back

1. From a connected device, open `192.168.1.1`.
2. **Advanced settings**, **Network**, **DHCP**, tick **Enable DHCP server**, **Save**.
3. On the Pi:

```bash
sudo pihole-FTL --config dhcp.active false
sudo systemctl restart pihole-FTL
```

## Limits

Pi-hole blocks domain names. Ads served from the same domain as the content,
such as YouTube ads, still get through.
