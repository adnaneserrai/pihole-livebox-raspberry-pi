# 3. SSH and static IP

## First boot

1. Eject the card properly.
2. Insert it into the Pi.
3. Plug an **Ethernet cable** into the router (more reliable than Wi-Fi to begin with).
4. Plug in the power supply.
5. Wait 2 to 3 minutes.

| LED | Meaning |
|---|---|
| Solid red | Power is fine |
| Blinking green | The card is being read |
| Green off | The card is not read |

## Connecting

```bash
ssh user@adsblocker.local
```

If the `.local` name does not resolve:

1. Open the router page: `192.168.1.1`.
2. Go to **My connected devices**.
3. Find the device named after the hostname.
4. Use its IP address: `ssh user@192.168.1.X`.

### Why `.local` fails

| Cause | What to try |
|---|---|
| The Pi is not on the network yet | Wait, or plug in an Ethernet cable |
| 5 GHz Wi-Fi only | The Pi 3 supports 2.4 GHz only |
| Wrong Wi-Fi name or password in Imager | Write the card again |
| mDNS resolution unavailable on Windows | Use the IP address |

### Browser warning on the Livebox page

The page `https://192.168.1.1` uses an internal certificate signed by Orange.
The browser shows `ERR_CERT_INVALID`.
On your own network, continue with **Advanced** then **Proceed**, or use `http://192.168.1.1`.

## Why a static IP

Pi-hole must always have the same address.
Devices use it as their DNS server. If it changes, name resolution stops working.

## Recommended method: DHCP reservation in the router

On the Livebox:

1. **Advanced settings**, **Network**, **DHCP**.
2. Section **Static DHCP leases**, **Add**.
3. Enter the **MAC address** of the Pi's Ethernet interface and the IP you want (here `192.168.1.48`).
4. Save.

Raspberry Pi MAC addresses start with `B8:27:EB` or `DC:A6:32`.
The Ethernet and Wi-Fi interfaces have **two different MAC addresses**. Reserve the wired one.

## Alternative method: static IP on the Pi

With NetworkManager (recent Raspberry Pi OS):

```bash
nmcli con show
```

Find the name of the Ethernet connection (for example `netplan-eth0` or `Wired connection 1`).

```bash
sudo nmcli con mod "NAME" ipv4.method manual \
  ipv4.addresses 192.168.1.48/24 \
  ipv4.gateway 192.168.1.1 \
  ipv4.dns 1.1.1.2
sudo nmcli con up "NAME"
```

### Mistake to avoid in `nmtui`

On the **Edit Connection** screen with `IPv4 CONFIGURATION <Manual>`:

![nmtui with the mistake: address without /24 and empty gateway](images/nmtui-static-ip.png)

| Field | Wrong | Right |
|---|---|---|
| Addresses | `192.168.1.48` | `192.168.1.48/24` |
| Gateway | empty | `192.168.1.1` |
| DNS servers | empty | `1.1.1.2` |

Without a gateway, the Pi has no Internet access.
Another option: switch back to **Automatic** if the IP is already reserved in the router.

## Checking

```bash
ip -4 a show eth0
ping -c 3 192.168.1.1
ping -c 3 1.1.1.1
ping -c 3 google.com
```

| Test | If it fails |
|---|---|
| Ping the router | Local network problem |
| Ping `1.1.1.1` | Gateway problem |
| Ping `google.com` | DNS problem |

## Turning off the Pi's Wi-Fi

Once on Ethernet, turn Wi-Fi off.
Two interfaces on the same network disturb the Pi-hole DHCP server (see [DHCP](06-dhcp-pihole-livebox.md)).

```bash
sudo nmcli radio wifi off
```
