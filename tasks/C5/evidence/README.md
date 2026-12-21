# C5 evidence

The C5 root creates target-tracking scaling and weekday pre-scale/return schedules. Run `tests/load/k6-smoke.js` at the target 5x concurrency, fill `capacity-observation.csv` from CloudWatch/ASG/k6 observations, then run `python3 evidence/plot-capacity.py evidence/capacity-observation.csv` to produce the capacity-vs-load graph. Run `capstone/jobs/test-restart.sh` locally to demonstrate checkpoint/restart behavior; the AWS batch/instance-loss run remains pending.
