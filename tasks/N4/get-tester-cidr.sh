#!/usr/bin/env bash
set -euo pipefail
IP="$(curl -4 -fsS https://checkip.amazonaws.com | tr -d '[:space:]')"
python3 - "$IP" <<'PYCODE'
import ipaddress,sys
print(ipaddress.ip_network(sys.argv[1] + "/32", strict=False))
PYCODE
echo "Use the CIDR above as blocked_cidr for the temporary test plan; restore 203.0.113.0/24 afterward."
