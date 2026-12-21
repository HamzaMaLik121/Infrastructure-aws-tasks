# I3 — Workload Access Matrix

Bucket: `bootcamp-i3-workloads-<account-id>-ap-south-1` (re-capture after applying I3 in ap-south-1)

| Workload | Get photos/ | Put photos/ | Get pod/ | Put pod/ | Get reports/ | Put reports/ | ListBucket |
|---|---|---|---|---|---|---|---|
| notes-api | Allow | Allow | Deny | Deny | Deny | Deny | Deny |
| tasks-api | Deny | Deny | Allow | Allow | Deny | Deny | Deny |
| nightly-reconciliation | Allow | Deny | Allow | Deny | Deny | Allow | Deny |

Validation: 21 IAM policy simulation checks passed.

The policy design grants only the required object operations and prefixes.
Bucket listing is denied to all three workloads.

Evidence command: ./test-access.sh
Raw test output: evidence/access-matrix.txt
