#!/bin/bash
set -e

BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$BASE_DIR/terraform"

"$BASE_DIR/scripts/init_backend.sh"

terraform apply -var-file="$BASE_DIR/envs/common.tfvars"

cd "$BASE_DIR"
echo "Deployment complete!"
