# EC2 Office Hours Scheduler

## 1. Overview

This project automates the **start and stop of EC2 instances** based on office hours. It:

- Starts instances at 09:00 IST and stops them at 20:00 IST (Monday–Saturday)  
- Targets instances tagged with `AutoSchedule=OfficeHours`  
- Skips instances in production (`Environment=prod`)  
- Sends notifications to a **Google Chat channel** when instances are started or stopped  
- Uses Terraform for infrastructure as code and manages Lambda, EventBridge rules, IAM roles, and backend state

#### High level architecture details

**Application Workflow**
- This flow represents what happens during periodic operations when the scheduler runs.

```mermaid
flowchart LR
    EventBridgeStart[EventBridge Rule<br/>Start @ 09:00 IST]
    EventBridgeStop[EventBridge Rule<br/>Stop @ 20:00 IST]

    Lambda[Lambda Function<br/>ec2-office-hours-scheduler]

    EC2[EC2 Instances<br/>Tag: AutoSchedule=OfficeHours]
    CloudWatch[CloudWatch Logs]
    GoogleChat[Google Chat Channel]

    EventBridgeStart -->|invoke| Lambda
    EventBridgeStop -->|invoke| Lambda

    Lambda -->|start / stop| EC2
    Lambda -->|logs| CloudWatch
    Lambda -->|status notification| GoogleChat

```

- Please find the further [Detailed Architecture & Documentation](docs/architecture.md)

--- 

## 2. Pre-requisites

Before setting up this project, ensure you have:

- AWS Account with access to EC2, Lambda, IAM, S3, CloudWatch, and DynamoDB  
- **S3 bucket created** for Terraform backend, e.g.:  
  `coloredcow-devops-aws-bucket` (we will use folder `ec2-office-hours-scheduler/` inside this bucket)  
- Terraform v1.5+  
- AWS CLI v2 with a named profile (`coloredcow` or your project name)  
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

---

## 7. DevOps standards — read before you change

This repo follows the DevOps hub's standards in [`coloredcow-devops/baselines/`](https://github.com/ColoredCow/coloredcow-devops/tree/main/baselines) (the hub is private to the ColoredCow GitHub org). Lessons flow up from here (section 8, below); the standards flow back down.

**Before working in an area, read its hub page** and follow it, or say in the PR why not:

| When you touch | Read |
|---|---|
| the schedule, tags, the production guard | [Cost hygiene](https://github.com/ColoredCow/coloredcow-devops/blob/main/baselines/cost-hygiene.md) item 2.1 |
| the chat webhook passed to the Lambda | [Secrets](https://github.com/ColoredCow/coloredcow-devops/blob/main/baselines/secrets.md) |
| the Lambda's IAM role | [Access and IAM](https://github.com/ColoredCow/coloredcow-devops/blob/main/baselines/access-iam.md) item 2.2: scope the instances it may touch as well as the actions |

For anything else, start from the hub's [baselines index](https://github.com/ColoredCow/coloredcow-devops/blob/main/baselines/README.md#start-here). In a Claude session, the `coloredcow-devops` plugin answers from these pages: `/plugin marketplace add ColoredCow/coloredcow-devops`, then `/plugin install coloredcow-devops@coloredcow-devops`.

**When a change here alters what a standard says, or departs from it, name the item in the PR** (for example "cost hygiene 2.1") and send the lesson the usual way, so the hub page and its [fleet scorecard](https://github.com/ColoredCow/coloredcow-devops/blob/main/fleet/scorecard.md) stay true.

---

## 8. DevOps Learnings

This repo is a DevOps spoke of [`ColoredCow/coloredcow-devops`](https://github.com/ColoredCow/coloredcow-devops) — the hub that consolidates what the fleet teaches. Project-specific DevOps learnings (and the patterns harvested up to the hub) live in [`DEVOPS_LEARNINGS.md`](DEVOPS_LEARNINGS.md).

**When you complete work that teaches a DevOps-function lesson** — a new cost lever, a safety guard, a scoping decision, a capability gained or a gap found — record one line there *in the same change* as the work (backward-integration: extract from work done, never pre-write). Tag it **specific** (stays here) or **generic** (also flagged for harvest to the hub). **No secrets** — no webhook URL, bucket/region, account or instance IDs; teach the pattern, not the asset. See the file's header for the full ritual.
