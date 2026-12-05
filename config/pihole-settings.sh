#!/usr/bin/env bash
# Re-applies the Pi-hole settings used in this repository.
# Run it on the Pi, after reviewing the values below.
# This script can enable Pi-hole DHCP: turn off the router's DHCP afterwards
# (see docs/06-dhcp-pihole-livebox.md) and keep a way to roll back.

set -eu

# --- Values to adapt to your network ---
DHCP_START="192.168.1.50"
DHCP_END="192.168.1.150"
ROUTER_IP="192.168.1.1"
LEASE_TIME="24h"
# Direct upstream. With Unbound over DoT (docs/11-encrypted-dns-unbound.md), use:
# UPSTREAMS='["127.0.0.1#5335"]'
UPSTREAMS='["1.1.1.2","1.0.0.2"]'
# Set to "true" to enable Pi-hole DHCP. Left to "false" as a precaution.
ENABLE_DHCP="false"
# ---------------------------------------

printf 'Upstream DNS: %s\n' "${UPSTREAMS}"
sudo pihole-FTL --config dns.upstreams "${UPSTREAMS}"

printf 'DHCP: %s -> %s, router %s, lease %s\n' "${DHCP_START}" "${DHCP_END}" "${ROUTER_IP}" "${LEASE_TIME}"
sudo pihole-FTL --config dhcp.start "${DHCP_START}"
sudo pihole-FTL --config dhcp.end "${DHCP_END}"
sudo pihole-FTL --config dhcp.router "${ROUTER_IP}"
sudo pihole-FTL --config dhcp.leaseTime "${LEASE_TIME}"
sudo pihole-FTL --config dhcp.logging false

if [ "${ENABLE_DHCP}" = "true" ]; then
    printf 'Enabling Pi-hole DHCP.\n'
    sudo pihole-FTL --config dhcp.active true
else
    printf "Pi-hole DHCP not enabled (ENABLE_DHCP=false).\n"
fi

# The Pi's Wi-Fi disturbs DHCP when Ethernet is on the same network.
sudo nmcli radio wifi off

sudo systemctl restart pihole-FTL
printf 'Done. Verify with ./scripts/check-pihole.sh\n'
