# C9 — AZ impairment runbook

## Guardrails

- Use a disposable lab stack and a pre-approved maintenance window. Never inject an AZ fault into production.
- Before starting, save the ASG's current `VPCZoneIdentifier`, desired/min/max capacity, ALB target health and a baseline k6 result.
- Confirm at least two healthy AZ subnets remain. The script refuses to proceed otherwise.

## Response sequence

1. **Announce:** record UTC timestamp, impaired AZ, operator and incident ID in `evidence/game-day-timeline.csv`.
2. **First action:** confirm the impairment is AZ-scoped and not an application-wide regression.
3. **Move placement:** run `IMPAIRED_AZ=... ASG_NAME=... ./evidence/scripts/remove-impaired-az.sh`. It removes only the impaired AZ's subnet IDs from the ASG and raises desired capacity to three.
4. **Traffic verification:** inspect ALB target health and run `k6-smoke.js`; record customer error rate and healthy capacity. Do not continue if capacity falls below 90% or errors exceed the agreed threshold.
5. **Capacity rebuild:** wait for three healthy stable instances across the remaining AZs and confirm the canary group is not masking a stable-tier issue.
6. **Recovery:** confirm the impaired AZ is healthy and the subnet is safe to reintroduce.
7. **Return:** run `ORIGINAL_SUBNETS=... ASG_NAME=... ./evidence/scripts/restore-all-azs.sh`; wait for balanced placement and re-run k6.
8. **Close:** fill all timestamps, k6 error rates, target health and capacity fields in the CSV. Record follow-up automation and estimated monthly cost.

## Rollback

If remaining-AZ capacity or target health deteriorates, restore the saved original subnet list and desired capacity, then stop the game day. Keep the ALB serving healthy targets; do not terminate instances manually as a first response.
