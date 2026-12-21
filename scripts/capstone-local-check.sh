#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="$ROOT/capstone/rahbar-api"
TMP="$(mktemp -d)"
PID=''
cleanup() { [[ -z "$PID" ]] || kill "$PID" 2>/dev/null || true; rm -rf "$TMP"; }
trap cleanup EXIT
cd "$APP"
LOG_FILE="$TMP/api.log" APP_VERSION=local-test PORT=18080 python3 server.py >"$TMP/server.out" 2>&1 & PID=$!
for _ in $(seq 1 30); do
  if curl -fsS http://127.0.0.1:18080/health >/dev/null 2>&1; then break; fi
  sleep 1
done
BASE_URL=http://127.0.0.1:18080 python3 "$ROOT/tests/integration/test_api.py"
LOG_FILE="$TMP/bad-api.log" APP_VERSION=canary-test APP_BAD_RELEASE=true PORT=18081 python3 server.py >"$TMP/bad-server.out" 2>&1 & BAD_PID=$!
for _ in $(seq 1 30); do
  if curl -fsS http://127.0.0.1:18081/health >/dev/null 2>&1; then break; fi
  sleep 1
done
bad_status="$(curl -sS -o "$TMP/bad-response.json" -w '%{http_code}' http://127.0.0.1:18081/api/v2/status)"
[[ "$bad_status" == "500" ]]
[[ "$(curl -sS -o /dev/null -w '%{http_code}' http://127.0.0.1:18081/health)" == "200" ]]
[[ "$(curl -sS -o /dev/null -w '%{http_code}' http://127.0.0.1:18081/api/v1/status)" == "200" ]]
kill "$BAD_PID" 2>/dev/null || true
python3 "$ROOT/capstone/jobs/nightly-reconciliation.py" --items 50 --batch-size 10 --checkpoint "$TMP/checkpoint.json" --pause 0 >/dev/null
grep -q 'client_ip=127.0.0.1' "$TMP/api.log"
echo 'PASS: local API endpoints, legacy route, release, slow request and checkpoint job.'
