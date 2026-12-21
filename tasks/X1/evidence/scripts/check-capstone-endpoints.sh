#!/usr/bin/env bash
set -euo pipefail
: "${BASE_URL:?Set BASE_URL to the ALB/Global Accelerator hostname}"
for path in /health /api/v2/status /api/v1/status /release /db/health; do
  echo "===== $path ====="
  curl -fsS --max-time 10 "${BASE_URL}${path}"
  echo
done
