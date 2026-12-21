#!/usr/bin/env bash
set -euo pipefail
INSTANCE_ID="${1:?Usage: ./port-forward-example.sh i-INSTANCE DB_HOST [LOCAL_PORT] [REMOTE_PORT]}"
DB_HOST="${2:?Provide private DB endpoint}"
LOCAL_PORT="${3:-15432}"
REMOTE_PORT="${4:-5432}"
aws ssm start-session --target "$INSTANCE_ID" --document-name AWS-StartPortForwardingSessionToRemoteHost --parameters "host=$DB_HOST,portNumber=$REMOTE_PORT,localPortNumber=$LOCAL_PORT"
