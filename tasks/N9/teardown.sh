#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
echo "N9 has no persistent network infrastructure of its own."
echo "Delete every Reachability Analyzer path created during the game day with ./cleanup-analysis.sh PATH_ID."
