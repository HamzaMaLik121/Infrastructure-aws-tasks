# Rahbar capstone demo assets

- `rahbar-api/`: dependency-light Python app (web dashboard at `/` plus JSON API), Dockerfile, Compose file and endpoint documentation.
- `jobs/nightly-reconciliation.py`: checkpointed, restartable nightly-job example.
- `rollback/`: Lambda source and deployment ZIP used by the canary 5xx alarm in `modules/rahbar-platform`.

Run `../scripts/capstone-local-check.sh` from the repository root to test the API and checkpoint job locally. Cloud resources are not created by local checks.
