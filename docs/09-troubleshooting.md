# 9. Troubleshooting

Every problem encountered during the setup, with its cause and fix.

## SD card and system

| Symptom | Cause | Fix |
|---|---|---|
| `Verifying write failed` in Imager | Faulty card, reader or port | Change port or reader, `diskpart clean`, test with H2testw, replace the card |
| `Error writing to storage device during preparing` | Same family of causes | Same |
| Card seen as a single empty FAT32 partition | The image was not written | Write the card again with Imager |
| Card missing from File Explorer after writing | No drive letter | **Disk Management**, right-click the partition, **Change Drive Letter and Paths** |
| Green LED off at boot | Card not read | Write again or change the card |

## Connecting to the Pi

| Symptom | Cause | Fix |
|---|---|---|
| `Could not resolve hostname` | Typo (`.loacl`), or the Pi is not on the network yet | Fix the typo, wait, use the IP address |
| `adsblocker.local` not found | mDNS unavailable, 5 GHz Wi-Fi, wrong Wi-Fi credentials | Plug in an Ethernet cable, look up the IP in the router |
| `Connection timed out` right after a reboot | The Pi has not finished booting | Wait 1 to 2 minutes |
| `ERR_CERT_INVALID` warning on `192.168.1.1` | Internal router certificate | Continue, or use `http://192.168.1.1` |

## Pi network

| Symptom | Cause | Fix |
|---|---|---|
| No Internet after manual setup in `nmtui` | Address without `/24`, empty gateway and DNS | `192.168.1.48/24`, `192.168.1.1`, `1.1.1.2` |
| `ping google.com` fails but `ping 1.1.1.1` works | DNS problem | Check the Pi's DNS servers |

## Pi-hole

| Symptom | Cause | Fix |
|---|---|---|
| `pihole: command not found` | Pi-hole is not installed | Run the installer |
| `dig: command not found` | `dnsutils` missing | `sudo apt install -y dnsutils` |
| `REFUSED` + `EDE 14 (Not Ready)` for normal domains | `dns.upstreams` is empty | `sudo pihole-FTL --config dns.upstreams '["1.1.1.2","1.0.0.2"]'`, then restart FTL |
| `Permission denied` on `pihole.toml` | Command run without `sudo` | Add `sudo` |
| `command not found` when pasting commands | The `user@host:~ $` prompt was pasted too | Paste the command only |
| `systemct1` | Typo (`1` instead of `l`) | `systemctl` |

## Blocklists

| Symptom | Cause | Fix |
|---|---|---|
| `Type: allowlist` on an ad list | List added as an allowlist | `UPDATE adlist SET type = 0 WHERE id = N;` then `pihole -g` |
| `(allowing …)` in the output of `pihole -g` | Same | Same |
| Red status for a list | Download failed | Check the address (**Raw** button), run `pihole -g` again |
| Memory climbing | Too many domains for 1 GB of RAM | Remove the heaviest list |

## DHCP

| Symptom | Cause | Fix |
|---|---|---|
| No Internet after turning off the router's DHCP | Pi-hole DHCP was not active | Tick the router's DHCP again from a connected device |
| `ipconfig /renew` hangs | No DHCP server answers | Same |
| `ERR_ADDRESS_UNREACHABLE` on `192.168.1.1` | The computer lost its IP address | Temporary static IP, or use a phone |
| `NCB … in use on a remote adapter` error during `/renew` | No valid DHCP answer | Fix the DHCP cause |
| `No DHCP leases found` in Pi-hole | No device has renewed its IP yet, or DHCP is down | Renew a lease, check port 67 |
| Pi-hole DHCP listens but does not answer | Pi on Ethernet and Wi-Fi on the same subnet | `sudo nmcli radio wifi off` |
| `ipconfig /release ping 192.168.1.1` rejected | Two commands on one line | Type them separately |
| `ipconfig /flushdns` asks for rights | Command prompt not run as administrator | Run as administrator |

## Windows

| Symptom | Cause | Fix |
|---|---|---|
| `DNS_PROBE_FINISHED_BAD_CONFIG` | The configured DNS does not answer (Pi-hole down or not ready) | Set DNS back to automatic, then troubleshoot Pi-hole |
| Ads still visible | Browser VPN, ad blocker, wrong network adapter, IPv6 | See below |
| Wrong adapter edited | Window of a WireGuard or VPN adapter | Check the window title (`Ethernet 2 Properties`) |

### If ads still get through

1. The browser **VPN** bypasses DNS: turn it off.
2. DNS is set on the wrong network adapter: check with `ipconfig /all`.
3. **IPv6** announces another DNS: test it with `nslookup`.
4. The browser's **secure DNS** is on (DoH in the settings): turn it off or point it to Pi-hole.
5. On mobile, the **4G/5G** network bypasses Pi-hole.
6. On iPhone, **iCloud Private Relay** bypasses Pi-hole.

## General rollback

If everything is broken and nobody has Internet access:

1. From a device that is still connected, open `192.168.1.1`.
2. **Advanced settings**, **Network**, **DHCP**.
3. Tick **Enable DHCP server** again.
4. **Save**.
5. On the Pi:

```bash
sudo pihole-FTL --config dhcp.active false
sudo systemctl restart pihole-FTL
```

6. On computers, set IP and DNS back to **automatic**.
