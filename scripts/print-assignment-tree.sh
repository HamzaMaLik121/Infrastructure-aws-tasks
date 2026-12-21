#!/usr/bin/env bash
set -euo pipefail
if command -v tree >/dev/null 2>&1; then
  tree -a -I '.terraform|.git|terraform.tfstate*|tfplan|.DS_Store' .
else
  find . -type f \
    -not -path '*/.terraform/*' \
    -not -path '*/.git/*' \
    -not -name 'terraform.tfstate*' \
    -not -name 'tfplan' | sort
fi
