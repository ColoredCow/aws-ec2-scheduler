# Setup and Configuration

### 1. Clone the repository
- Clone the git repository

  ```bash
  git clone <repo-url>
  cd ec2-office-hours-scheduler
  ```

### 2. Configure AWS CLI
- This project requires AWS credentials to provision and manage infrastructure resources.
- Configure an AWS CLI profile that Terraform and supporting scripts will use.
- You may choose any profile name that fits your setup; just ensure the same profile name is used consistently across Terraform, scripts, and CLI commands.
```bash
aws configure --profile coloredcow
```

### 3. Ensure S3 Bucket Exists

- Terraform uses an S3 bucket for remote state storage. Make sure the bucket exists
- Bucket name is configure in envs/common.tfvars, if setting up new, use the name suites best for your usecase.

```bash
aws s3 ls s3://coloredcow-devops-aws-bucket --profile coloredcow
```

- If it doesn’t exist, create it:
```bash
aws s3 mb s3://coloredcow-devops-aws-bucket --profile coloredcow
```
- The Terraform state will be stored under folder: ec2-office-hours-scheduler/ inside this bucket.

### 4. Ensure DynamoDB Table Exists (Used for State Locking)

- Terraform uses a DynamoDB table to lock the state file during operations like apply and destroy, preventing accidental concurrent changes.

- Ensure the DynamoDB table configured in envs/common.tfvars exists:
  ```bash
  aws dynamodb describe-table \
      --table-name terraform-locks \
      --profile coloredcow
  ```

- If the table does not exist, create it:
  ```bash 
  aws dynamodb create-table \
    --table-name terraform-locks \
    --attribute-definitions AttributeName=LockID,AttributeType=S \
    --key-schema AttributeName=LockID,KeyType=HASH \
    --billing-mode PAY_PER_REQUEST \
    --profile coloredcow
  ```

### 4. Configure Terraform Variables

- This project uses Terraform variable files to manage environment-specific configuration.
- Create your local configuration file by copying the provided example and updating it with values appropriate for your environment:


  ```bash
  cp envs/common.tfvars.example envs/common.tfvars
  ```
  > The common.tfvars file is intentionally excluded from version control.
  Make sure to review and update all required values before proceeding with deployment.

### 5. Initialize Terraform with S3 Backend

- Instead of hardcoding the S3 backend, we use variables from `envs/common.tfvars`.

- Run the helper script:

  ```bash
  ./scripts/init_backend.sh
  ```

- This reads the S3 bucket, DynamoDB table, key, region, and profile from common.tfvars and initializes Terraform.

### 6. Verify Backend

- Check the S3 bucket for terraform.tfstate and DynamoDB table for locks.

### 7. Optional: Inspect Lambda code

- Lambda function is located in `lambda/ec2_scheduler.py`