#!/usr/bin/env bash
set -euo pipefail

# initialize providers (upgrade if needed)
terraform init -input=false -upgrade

# apply (creates VM and startup-script runs ansible on the instance)
terraform apply -auto-approve

# to destroy non-interactively use:
# terraform destroy -auto-approve
