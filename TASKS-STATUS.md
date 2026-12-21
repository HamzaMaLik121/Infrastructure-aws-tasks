# Task status snapshot

- I1/I2: applied work preserved; do not recreate blindly. I3: Terraform validated, not currently deployed in the live account.
- I7: contractor offboarding actions done; reviewer/evidence closure remains.
- I4-I6/I8 and N1-N9: implementation files retained from the IAM/Networking work; AWS deployment/evidence is task-dependent.
- C1-C9/X1: compute and capstone implementations are included and Terraform-validated. AWS-dependent acceptance checks and evidence remain to be run on the user's Mac/AWS account.

Every build script is plan-only. No task applies automatically. Review each plan, costs and account-level effects before manually applying one task at a time.
