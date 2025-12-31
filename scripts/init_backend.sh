#!/bin/bash
set -e

cd "$(dirname "$0")/../terraform"

# Load variables from tfvars
TFVARS_FILE="../envs/common.tfvars"

# Extract values using grep and awk
S3_BUCKET=$(grep '^s3_bucket' $TFVARS_FILE | awk -F= '{print $2}' | xargs)
S3_KEY=$(grep '^s3_key' $TFVARS_FILE | awk -F= '{print $2}' | xargs)
DYNAMODB_TABLE=$(grep '^dynamodb_table' $TFVARS_FILE | awk -F= '{print $2}' | xargs)
AWS_REGION=$(grep '^aws_region' $TFVARS_FILE | awk -F= '{print $2}' | xargs)
AWS_PROFILE=$(grep '^aws_profile' $TFVARS_FILE | awk -F= '{print $2}' | xargs)

echo "Initializing Terraform backend with the following configuration:"
echo "S3 Bucket: $S3_BUCKET"
echo "S3 Key: $S3_KEY"
echo "DynamoDB Table: $DYNAMODB_TABLE"
echo "AWS Region: $AWS_REGION"
echo "AWS Profile: $AWS_PROFILE"


terraform init -reconfigure \
  -backend-config="bucket=$S3_BUCKET" \
  -backend-config="key=$S3_KEY" \
  -backend-config="region=$AWS_REGION" \
  -backend-config="profile=$AWS_PROFILE" \
  -backend-config="dynamodb_table=$DYNAMODB_TABLE"
