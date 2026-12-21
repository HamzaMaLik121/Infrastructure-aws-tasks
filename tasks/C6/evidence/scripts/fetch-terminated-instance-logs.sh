#!/usr/bin/env bash
set -euo pipefail
: "${LOG_BUCKET:?Set LOG_BUCKET output from Terraform}"
aws s3 ls "s3://${LOG_BUCKET}/instances/" --recursive
