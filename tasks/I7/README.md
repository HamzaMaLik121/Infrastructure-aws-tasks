# I7 — Offboarding and an access review

This is an evidence-led IAM operations task, not a standalone Terraform deployment. `review.sh` and `analyze-review.py` are read-only; `shrink-policy.sh` changes a customer-managed policy only after a reviewed policy file and typed confirmation; `offboard.sh` disables credentials and removes grants/memberships after typed confirmation; `verify-workload-roles.sh` checks the independent I3 roles.
