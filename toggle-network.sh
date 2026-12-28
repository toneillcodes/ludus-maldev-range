#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="${SCRIPT_DIR}/dev-range.yml"
RANGE_ID="DEV"

if [[ ! -f "$CONFIG_FILE" ]]; then
  echo "Config file not found: $CONFIG_FILE" >&2
  exit 1
fi

case "${1:-}" in
  on)
    NEW_VAL="ACCEPT"
    ;;
  off)
    NEW_VAL="DROP"
    ;;
  status)
    grep -E "^\s*external_default:" "$CONFIG_FILE" || echo "external_default not set (defaults to ACCEPT)"
    exit 0
    ;;
  *)
    echo "Usage: $0 {on|off|status}" >&2
    exit 1
    ;;
esac

if grep -qE "^\s*external_default:" "$CONFIG_FILE"; then
  sed -i -E "s/^(\s*external_default:\s*).*/\1${NEW_VAL}/" "$CONFIG_FILE"
else
  echo "Error: 'external_default:' not found in $CONFIG_FILE. Add it under 'network:' first." >&2
  exit 1
fi

echo "[*] Setting external_default to ${NEW_VAL} for range ${RANGE_ID}..."
ludus -r "$RANGE_ID" range config set -f "$CONFIG_FILE"

echo "[*] Applying network firewall rules..."
ludus -r "$RANGE_ID" range deploy -t network

echo "[+] Done. Outbound internet is now ${1^^} (${NEW_VAL})."
