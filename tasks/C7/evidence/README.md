# C7 evidence

The implementation creates stable/canary target groups, a 90/10 weighted listener, a CloudWatch alarm on canary target 5xx, an EventBridge rule, and a least-privilege Lambda that changes the listener to 100% stable when the alarm enters ALARM. C7 enables `simulate_bad_canary=true` so `/api/v2/status` returns 500 on the canary while `/health` remains healthy; k6 traffic should trip the alarm and rollback. Turn this flag off after capturing the exercise. `scripts/rollback-canary.sh` remains a manual break-glass alternative.

Capture: alarm configuration, EventBridge rule, Lambda invocation history, listener action before/after, k6 error rate during the bad release, and elapsed detection/recovery time. No AWS-side rollback has yet been executed.
