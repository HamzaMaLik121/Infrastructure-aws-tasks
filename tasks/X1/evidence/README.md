# X1 evidence

The source package contains the demo API, local test harness, k6 scripts, architecture, traceability matrix, cost model and AWS deployment checks. Local API tests are repeatable and may be run without AWS using `../../scripts/capstone-local-check.sh`.

AWS-dependent evidence is intentionally pending until the user applies the reviewed plans: clean-region build, RDS connectivity/isolation, HTTPS/TLS 1.1 refusal (requires a valid ACM certificate ARN), canary distribution, backup restore, AZ game day, teardown and zero remaining Project=bootcamp resources in both regions. Do not replace pending evidence with invented output.
