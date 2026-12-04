# 1. Hardware

## What was bought

A second-hand bundle for about **€48**:

| Item | Typical price (second-hand) |
|---|---|
| Raspberry Pi 3 Model B V1.2 | €30 to €40 |
| Power supply | €5 to €8 |
| Case | €3 to €5 |
| 16 GB microSD card | €4 to €6 |
| **Total** | **€42 to €59** |

€48 is a fair price for this bundle.

## Raspberry Pi 3 Model B specifications

| Feature | Value |
|---|---|
| Processor | 4 ARM cores at 1.2 GHz |
| Memory | 1 GB |
| Network | 100 Mbit/s Ethernet, 2.4 GHz Wi-Fi, Bluetooth |
| USB | 4 USB 2.0 ports |

The Pi 3 supports **2.4 GHz Wi-Fi only**.

## What this Pi can do

| Use | Suitable |
|---|---|
| Pi-hole (network-wide ad blocker) | Yes |
| WireGuard server (VPN) | Yes |
| Light file server | Yes |
| Retro gaming up to the PS1 | Yes |
| Web browsing with many tabs | No |

## To check on arrival

- The power supply delivers at least **5 V / 2.5 A**. Otherwise the Pi crashes or reboots.
- The SD card is genuine. Fake cards claim more capacity than they have.
- The Pi boots: solid red LED (power) and blinking green LED (card being read).

## Testing the SD card

| Tool | System |
|---|---|
| H2testw | Windows |
| F3 | Linux and macOS |

The test writes the whole card, then reads it back. It takes 10 to 20 minutes.
A card that fails the test must be replaced.

## Recommended card

SanDisk or Samsung, 16 to 32 GB, class 10, A1 or A2, bought from a reliable seller.
