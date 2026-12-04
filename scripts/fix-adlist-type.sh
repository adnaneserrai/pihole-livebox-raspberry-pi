#!/usr/bin/env bash
# Turns a Pi-hole list into a blocklist (type 0), then rebuilds gravity.
# Usage: ./scripts/fix-adlist-type.sh LIST_ID
# Read the ID with:
#   sudo pihole-FTL sqlite3 /etc/pihole/gravity.db "SELECT id, type, address FROM adlist;"

set -eu

GRAVITY_DB="/etc/pihole/gravity.db"

if [ "$#" -ne 1 ]; then
    printf 'Usage: %s LIST_ID\n' "$0" >&2
    exit 2
fi

list_id="$1"

# The ID must be an integer: it is inserted into an SQL query.
case "${list_id}" in
    ''|*[!0-9]*)
        printf "Invalid ID: '%s' (integer expected)\n" "${list_id}" >&2
        exit 2
        ;;
esac

exists="$(sudo pihole-FTL sqlite3 "${GRAVITY_DB}" "SELECT count(*) FROM adlist WHERE id = ${list_id};" | tr -d '[:space:]')"
if [ "${exists}" != "1" ]; then
    printf "No list with ID %s.\n" "${list_id}" >&2
    exit 1
fi

printf 'Before:\n'
sudo pihole-FTL sqlite3 "${GRAVITY_DB}" "SELECT id, type, address FROM adlist WHERE id = ${list_id};"

sudo pihole-FTL sqlite3 "${GRAVITY_DB}" "UPDATE adlist SET type = 0 WHERE id = ${list_id};"

printf 'After:\n'
sudo pihole-FTL sqlite3 "${GRAVITY_DB}" "SELECT id, type, address FROM adlist WHERE id = ${list_id};"

printf 'Rebuilding the lists (may take several minutes)...\n'
sudo pihole -g

printf '\nIn the output, check for "blocking" on the list and "antigravity domains: 0".\n'
