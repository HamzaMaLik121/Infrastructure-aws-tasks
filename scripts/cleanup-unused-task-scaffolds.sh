#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
FILES=(
  "tasks/I7/main.tf" "tasks/I7/outputs.tf" "tasks/I7/providers.tf" "tasks/I7/versions.tf" "tasks/I7/variables.tf" "tasks/I7/terraform.tfvars.example"
  "tasks/I8/main.tf" "tasks/I8/outputs.tf" "tasks/I8/providers.tf" "tasks/I8/versions.tf" "tasks/I8/variables.tf" "tasks/I8/terraform.tfvars.example"
  "tasks/N1/main.tf" "tasks/N1/outputs.tf" "tasks/N1/providers.tf" "tasks/N1/versions.tf" "tasks/N1/variables.tf" "tasks/N1/terraform.tfvars.example"
  "tasks/N9/main.tf" "tasks/N9/outputs.tf" "tasks/N9/providers.tf" "tasks/N9/versions.tf" "tasks/N9/variables.tf" "tasks/N9/terraform.tfvars.example"
  "tasks/I2/README copy.md"
)
echo "These are unnecessary Terraform scaffolds or a duplicate README for tasks that do not use Terraform:"
for f in "${FILES[@]}"; do [[ -e "$f" ]] && echo "  $f"; done
read -r -p "Type REMOVE-UNUSED-SCAFFOLDS to remove only the listed files: " answer
[[ "$answer" == "REMOVE-UNUSED-SCAFFOLDS" ]] || { echo "No files removed."; exit 1; }
for f in "${FILES[@]}"; do [[ -e "$f" ]] && rm "$f"; done
if [[ -f tasks/I1/assignment-public-key.asc && ! -s tasks/I1/assignment-public-key.asc ]]; then
  rm tasks/I1/assignment-public-key.asc
  echo "Removed the zero-byte I1 PGP public-key placeholder. Supply a valid public key only if you need to reapply that resource."
fi
echo "Cleanup complete. No Terraform state, tfvars, or AWS resources were touched."
