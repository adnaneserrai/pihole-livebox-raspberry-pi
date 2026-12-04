#!/usr/bin/env bash
# Checks the state of Pi-hole. Read-only: changes nothing.
# Usage: ./scripts/check-pihole.sh [PI_IP]
# Run it on the Pi. Needs sudo to read the configuration.

set -u

PI_IP="${1:-192.168.1.48}"
BLOCKED_DOMAIN="doubleclick.net"
NORMAL_DOMAIN="google.com"
GRAVITY_DB="/etc/pihole/gravity.db"

fail=0

ok()   { printf '[ OK ] %s\n' "$1"; }
ko()   { printf '[FAIL] %s\n' "$1"; fail=$((fail + 1)); }
info() { printf '[ .. ] %s\n' "$1"; }

need() {
    if ! command -v "$1" >/dev/null 2>&1; then
        printf 'Missing command: %s\n' "$1" >&2
        [ "$1" = "dig" ] && printf 'Install it with: sudo apt install -y dnsutils\n' >&2
        exit 2
    fi
}

need dig
need ss
need pihole-FTL

# 1. IP address of the Ethernet interface
if ip -4 addr show eth0 2>/dev/null | grep -q "inet ${PI_IP}/"; then
    ok "eth0 has ${PI_IP}"
else
    ko "eth0 does not have ${PI_IP}"
fi

# 2. Gateway reachable
gateway="$(ip route 2>/dev/null | awk '/^default/ {print $3; exit}')"
if [ -n "${gateway}" ] && ping -c 1 -W 2 "${gateway}" >/dev/null 2>&1; then
    ok "gateway ${gateway} reachable"
else
    ko "gateway unreachable"
fi

# 3. Internet by IP
if ping -c 1 -W 2 1.1.1.1 >/dev/null 2>&1; then
    ok "Internet reachable (1.1.1.1)"
else
    ko "Internet unreachable"
fi

# 4. DNS service (port 53)
if sudo ss -tulpn 2>/dev/null | grep -q ':53 .*pihole-FTL'; then
    ok "pihole-FTL is listening on port 53"
else
    ko "pihole-FTL is not listening on port 53"
fi

# 5. DHCP service (port 67), only if enabled
dhcp_active="$(sudo pihole-FTL --config dhcp.active 2>/dev/null | tr -d '[:space:]')"
if [ "${dhcp_active}" = "true" ]; then
    if sudo ss -ulpn 2>/dev/null | grep -q ':67 .*pihole-FTL'; then
        ok "DHCP enabled and pihole-FTL is listening on port 67"
    else
        ko "DHCP enabled but nothing is listening on port 67"
    fi
else
    info "Pi-hole DHCP disabled"
fi

# 6. Two interfaces on the same subnet (cause of a silent DHCP)
ipv4_ifaces="$(ip -4 -o addr show scope global 2>/dev/null | awk '{print $2}' | sort -u | wc -l)"
if [ "${ipv4_ifaces}" -gt 1 ]; then
    ko "several interfaces have an IPv4 address (Wi-Fi to turn off? sudo nmcli radio wifi off)"
else
    ok "only one interface has an IPv4 address"
fi

# 7. Upstream DNS configured
upstreams="$(sudo pihole-FTL --config dns.upstreams 2>/dev/null)"
if [ -z "${upstreams}" ] || [ "${upstreams}" = "[]" ]; then
    ko "dns.upstreams is empty (REFUSED / Not Ready on normal domains)"
else
    ok "upstream DNS: ${upstreams}"
fi

# 8. Resolution: blocked domain
blocked="$(dig @127.0.0.1 "${BLOCKED_DOMAIN}" +short +time=3 +tries=1 2>/dev/null | head -n 1)"
if [ "${blocked}" = "0.0.0.0" ]; then
    ok "${BLOCKED_DOMAIN} is blocked (0.0.0.0)"
else
    ko "${BLOCKED_DOMAIN} is not blocked (answer: '${blocked}')"
fi

# 9. Resolution: normal domain
normal="$(dig @127.0.0.1 "${NORMAL_DOMAIN}" +short +time=3 +tries=1 2>/dev/null | head -n 1)"
if [ -n "${normal}" ] && [ "${normal}" != "0.0.0.0" ]; then
    ok "${NORMAL_DOMAIN} resolved (${normal})"
else
    ko "${NORMAL_DOMAIN} does not resolve"
fi

# 10. Lists: no allowlist by mistake
if [ -r "${GRAVITY_DB}" ] || sudo test -r "${GRAVITY_DB}" 2>/dev/null; then
    allow_count="$(sudo pihole-FTL sqlite3 "${GRAVITY_DB}" "SELECT count(*) FROM adlist WHERE type = 1;" 2>/dev/null | tr -d '[:space:]')"
    block_count="$(sudo pihole-FTL sqlite3 "${GRAVITY_DB}" "SELECT count(*) FROM adlist WHERE type = 0;" 2>/dev/null | tr -d '[:space:]')"
    info "blocklists: ${block_count:-?}, allowlists: ${allow_count:-?}"
    if [ "${allow_count:-0}" != "0" ]; then
        info "some lists are allowlists: check that they are meant to be"
        sudo pihole-FTL sqlite3 "${GRAVITY_DB}" "SELECT id, type, address FROM adlist WHERE type = 1;" 2>/dev/null
    fi
fi

printf '\n'
if [ "${fail}" -eq 0 ]; then
    printf 'Everything is fine.\n'
    exit 0
fi
printf '%d check(s) failed.\n' "${fail}"
exit 1
