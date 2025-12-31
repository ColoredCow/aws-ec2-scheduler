# EC2 Office Hours Scheduler

## 1. Overview

This project automates the **start and stop of EC2 instances** based on office hours. It:

- Starts instances at 09:00 IST and stops them at 20:00 IST (Monday–Saturday)  
- Targets instances tagged with `AutoSchedule=OfficeHours`  
- Skips instances in production (`Environment=prod`)  
- Sends notifications to a **Google Chat channel** when instances are started or stopped  
- Uses Terraform for infrastructure as code and manages Lambda, EventBridge rules, IAM roles, and backend state

#### High level architecture details
- [High Level Architecture](docs/architecture.md) 

--- 

## 2. Pre-requisites

Before setting up this project, ensure you have:

- AWS Account with access to EC2, Lambda, IAM, S3, CloudWatch, and DynamoDB  
- **S3 bucket created** for Terraform backend, e.g.:  
  `coloredcow-devops-aws-bucket` (we will use folder `ec2-office-hours-scheduler/` inside this bucket)  
- Terraform v1.5+  
- AWS CLI v2 with a named profile (`coloredcow`)  
- Python 3.12+ (for Lambda function)  
- macOS (or Linux) terminal  
- Google Chat room with a Webhook URL  

---

## 3. Detailed Documentation

For more detailed instructions, please refer to the `docs/` folder:

- [Setup and Configuration](docs/setup_and_configuration.md)  
- [Deploying the Infrastructure](docs/deploying_infrastructure.md)  
- [Backend (State Management)](docs/backend_state_management.md)  
- [Terraform Resources](docs/terraform_resources.md)  
- [Lambda Code](docs/lambda_code.md)  
- [Google Chat Setup](docs/google_chat_setup.md)  

---

## 4. Scripts

| Script                 | Purpose |
|------------------------|---------|
| `build_lambda.sh`       | Package Lambda code into a zip (optional if using Terraform `archive_file`) |
| `deploy.sh`             | Build Lambda (optional) + Terraform apply |
| `destroy.sh`            | Terraform destroy for cleaning up all resources |

---

## 5. Logging & Monitoring

- Lambda logs are available in **CloudWatch Logs** under `/aws/lambda/ec2-office-hours-scheduler`  
- EventBridge triggers are set up for start (09:00 IST) and stop (20:00 IST) - (Based on the time added in the envs/common.tfvars)
- Google Chat notifications provide immediate feedback on actions taken  

---

## 6. Notes for New Developers

- Adding new dependencies to Lambda → update `lambda/requirements.txt`  
- Updating schedules → modify EventBridge cron expressions in Terraform  
- Skipping production instances → controlled via `SKIP_ENVIRONMENT`  
- Scripts can be integrated into CI/CD pipelines
