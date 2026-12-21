#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
OLD="tasks/I2/README copy.md"
NEW="tasks/I2/README.md"
[[ -s "$NEW" ]] || { echo "Canonical README missing; refusing to remove duplicate."; exit 1; }
if [[ -f "$OLD" ]]; then
  echo "The substantive README copy has been promoted to $NEW."
  read -r -p "Type REMOVE-DUPLICATE to remove $OLD: " answer
  [[ "$answer" == "REMOVE-DUPLICATE" ]] || { echo "Kept duplicate."; exit 1; }
  rm "$OLD"
fi
