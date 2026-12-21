#!/usr/bin/env bash
set -euo pipefail
: "${BASE_URL:?Set BASE_URL to the ALB/Global Accelerator hostname}"
echo 'HTTP response (expect 301 when certificate_arn is configured):'
curl -sSI "http://${BASE_URL}/health" | head -n 1
echo 'HTTPS response:'
curl -sS "https://${BASE_URL}/api/v2/status"
echo
echo 'Legacy compatibility response:'
curl -sS "https://${BASE_URL}/api/v1/status"
echo
echo 'TLS 1.1 should fail:'
if curl -sS --tlsv1.1 --tls-max 1.1 "https://${BASE_URL}/health" -o /dev/null; then
  echo 'FAIL: TLS 1.1 handshake unexpectedly succeeded'; exit 1
else
  echo 'PASS: TLS 1.1 handshake refused by the configured TLS 1.2+ policy.'
fi
