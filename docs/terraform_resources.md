# Terraform Resources

This document explains the Terraform resources used in the EC2 Office Hours Scheduler project.

---

## 1. IAM Role for Lambda

Resource: `aws_iam_role.lambda_role`

- Name: `${var.lambda_function_name}-role`
- Trust policy: Allows Lambda service to assume the role
- Attached inline policy (`aws_iam_role_policy.lambda_policy`) includes:
  - `ec2:StartInstances`, `ec2:StopInstances`, `ec2:DescribeInstances`
  - `logs:CreateLogGroup`, `logs:CreateLogStream`, `logs:PutLogEvents`

---

## 2. Lambda Function

Resource: `aws_lambda_function.ec2_scheduler`

- Runtime: Python 3.11
- Handler: `ec2_scheduler.lambda_handler`
- Timeout: 30 seconds
- Environment variables:
  - `SCHEDULE_TAG_KEY`
  - `SCHEDULE_TAG_VALUE`
  - `SKIP_ENVIRONMENT`
  - `GOOGLE_CHAT_WEBHOOK`
- Code sourced from `archive_file.lambda_zip` (zipped `lambda/` folder)

---

## 3. EventBridge Rules

- **Start Rule** (`aws_cloudwatch_event_rule.start_rule`)
  - Cron: `09:00 IST (Mon–Sat)`
  - Targets Lambda to start instances
- **Stop Rule** (`aws_cloudwatch_event_rule.stop_rule`)
  - Cron: `20:00 IST (Mon–Sat)`
  - Targets Lambda to stop instances

EventBridge targets:
- `aws_cloudwatch_event_target.start_target`
- `aws_cloudwatch_event_target.stop_target`

Lambda permissions (`aws_lambda_permission`) are configured to allow EventBridge to invoke the function.

---

## 4. Backend

- **S3 Bucket:** `coloredcow-devops-aws-bucket/ec2-office-hours-scheduler/`
  - Stores `terraform.tfstate`
- **DynamoDB Table:** `terraform-locks`
  - Used for state locking to prevent concurrent apply/destroy

---

## 5. Variables

- `lambda_function_name` — Lambda function name
- `schedule_tag_key` — Tag key for auto-scheduled instances
- `schedule_tag_value` — Tag value for auto-scheduled instances
- `skip_environment` — Environment to skip (usually prod)
- `google_chat_webhook` — Google Chat webhook URL

