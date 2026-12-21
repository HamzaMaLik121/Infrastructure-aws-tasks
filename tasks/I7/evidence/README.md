# I7 evidence

Run `./build.sh` to collect a fresh read-only inventory and generate review candidates in `findings-generated.md`. Review `credential-report.csv`, user/group policy files and `keys-*.json`.

- Last-used evidence: inspect access-key `LastUsedDate` and service-last-accessed reports. They do not prove lifetime non-use.
- Policy reduction: create a least-privilege JSON policy from observed usage, run `./shrink-policy.sh POLICY_ARN new-policy.json`, retain `policy-before.json`, `policy-after.json` and validation output.
- Offboarding: `./offboard.sh devops-contractor` requires a typed confirmation and retains the IAM user for audit.
- Workload continuity: `./verify-workload-roles.sh` runs the I3 policy simulator regression and collects running instance/SSM status.
