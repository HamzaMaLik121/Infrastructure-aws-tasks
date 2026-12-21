#!/usr/bin/env bash
set -euo pipefail

IPV6="${1:?Usage: ./test-inbound-ipv6.sh APP_INSTANCE_IPV6 [PORT]}"
PORT="${2:-8080}"

if ! curl -6 --connect-timeout 5 -fsS https://api64.ipify.org >/dev/null; then
  echo "INCONCLUSIVE: This test host has no working IPv6 internet connection."
  exit 2
fi

echo "Testing inbound IPv6 connectivity to [$IPV6]:$PORT"

if nc -6 -vz -w 5 "$IPV6" "$PORT"; then
  echo "FAIL: Inbound IPv6 connection succeeded."
  exit 1
else
  echo "INCONCLUSIVE: Connection failed. Check the app security group and NACL"
  echo "to establish that inbound IPv6 is explicitly blocked."
  exit 2
fi
