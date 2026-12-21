#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
./diagnose-network.sh
echo "Snapshots collected. Coordinate partner fault injection and run ./analyze-path.sh for each failed path."
