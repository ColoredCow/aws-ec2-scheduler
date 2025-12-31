# Backend (State Management)

Terraform state is now managed using an **S3 bucket and DynamoDB table configured via `common.tfvars`**. 
Use `scripts/init_backend.sh` to initialize Terraform with these values:
- Bucket: `$s3_bucket` (from common.tfvars)
- Key: `$s3_key`
- Region: `$aws_region`
- Profile: `$aws_profile`
- DynamoDB Table: `$dynamodb_table`

#### Backend Initialization Issues

- If `terraform init` fails, ensure:
  - S3 bucket exists
  - DynamoDB table exists
  - Variables in `envs/common.tfvars` are correct
- You can run `./scripts/init_backend.sh` to reinitialize the backend safely.

---

## Context 
#### 1. S3 Bucket

- Bucket: `coloredcow-devops-aws-bucket/ec2-office-hours-scheduler/`  
- Stores the Terraform state file (`terraform.tfstate`)  
- Benefits:
  - Durable storage
  - Versioning
  - Remote collaboration

#### 2. DynamoDB Table

- Table: `terraform-locks`  
- Used for state locking to prevent concurrent Terraform runs  
- Ensures safe deployments when multiple team members work on the same infrastructure
