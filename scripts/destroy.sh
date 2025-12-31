#!/bin/bash
set -e

# Navigate to Terraform folder
cd "$(dirname "$0")/../terraform"

# Re-initialize Terraform backend (S3 + DynamoDB)
terraform init -reconfigure

# Destroy all resources
terraform destroy -var-file="../envs/common.tfvars"

cd ..
echo "All resources destroyed successfully!"
