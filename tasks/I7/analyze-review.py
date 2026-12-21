#!/usr/bin/env python3
"""Generate review candidates from IAM credential-report and key-last-used evidence."""
import csv
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parent
EVIDENCE = ROOT / "evidence"
REPORT = EVIDENCE / "credential-report.csv"
if not REPORT.exists():
    raise SystemExit("Missing evidence/credential-report.csv. Run ./build.sh first.")

now = datetime.now(timezone.utc)
def parse_date(value):
    if not value or value in ("N/A", "no_information", "not_supported"):
        return None
    try:
        return datetime.fromisoformat(value.replace("Z", "+00:00"))
    except ValueError:
        return None

findings = [
    "# IAM access-review candidates",
    "",
    f"Generated at {now.isoformat()}",
    "",
    "These are review candidates, not proof of lifetime non-use. Confirm with the manager, service owner, CloudTrail retention and service-specific telemetry before changing access.",
    "",
    "| IAM user | Candidate signal | Evidence |",
    "|---|---|---|",
]
with REPORT.open(newline="") as handle:
    for row in csv.DictReader(handle):
        username = row.get("user", "")
        if username == "<root_account>":
            continue
        signals = []
        password_enabled = row.get("password_enabled", "").lower() == "true"
        password_last = parse_date(row.get("password_last_used", ""))
        if password_enabled and password_last is None:
            signals.append("console password enabled; no last-used timestamp")
        elif password_last and (now - password_last).days >= 90:
            signals.append(f"console password last used {(now-password_last).days} days ago")
        for n in ("1", "2"):
            active = row.get(f"access_key_{n}_active", "").lower() == "true"
            last = parse_date(row.get(f"access_key_{n}_last_used_date", ""))
            if active and last is None:
                signals.append(f"access key {n} active; no last-used timestamp")
            elif active and (now - last).days >= 90:
                signals.append(f"access key {n} last used {(now-last).days} days ago")
        if not password_enabled and row.get("access_key_1_active") != "true" and row.get("access_key_2_active") != "true":
            signals.append("no active console password or access keys")
        if signals:
            findings.append(f"| `{username}` | " + "; ".join(signals) + " | credential-report.csv |")

output = "\n".join(findings) + "\n"
(EVIDENCE / "findings-generated.md").write_text(output)
print(output)
