# C8 — TLS ingress, stable addresses and canary traffic

Implementation is in `main.tf`; outputs are in `outputs.tf`. `build.sh` runs format check, init, validate and plan only. It does not apply. Review `terraform show tfplan` and estimated cost before manual apply. `teardown.sh` requires the task-local state file and an exact confirmation string.

See `design.md`, `diagram.mmd`, and `evidence/acceptance-checklist.md`. The acceptance checks that require AWS deployment remain pending until evidence is captured.
