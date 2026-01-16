## High Level Architecture
This project is divided into two clear perspectives:

1. Application Workflow (Runtime Behavior) – what runs every day automatically
2. Development & Infrastructure Workflow – how the system is provisioned and managed.

### Application Workflow (Runtime)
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

#### What happens:

- EventBridge triggers Lambda based on office-hour schedules.
- Lambda starts or stops EC2 instances based on tags.
- Execution logs are pushed to CloudWatch.
- A notification with action and instance details is sent to Google Chat.

### Development & Infrastructure Workflow

- This flow explains how the infrastructure is created, configured, and maintained.

```mermaid
flowchart TB
    Dev[Developer / DevOps Engineer]

    TerraformCLI[Terraform CLI]
    AWSCLI[AWS CLI<br/>profile: coloredcow]

    S3[(S3 Backend<br/>terraform.tfstate)]
    DynamoDB[(DynamoDB<br/>State Locking)]

    IAM[IAM Roles & Policies]
    Lambda[Lambda Function]
    EventBridge[EventBridge Rules]
    EC2[EC2 Instances]

    Dev --> AWSCLI
    Dev --> TerraformCLI

    TerraformCLI -->|init_backend.sh| S3
    TerraformCLI --> DynamoDB

    TerraformCLI --> IAM
    TerraformCLI --> Lambda
    TerraformCLI --> EventBridge
    TerraformCLI --> EC2
```

#### What this shows:
- Developers deploy infrastructure using Terraform.
- Terraform state is stored in S3 with DynamoDB used for locking.
- Terraform provisions IAM roles, Lambda, EventBridge rules, and EC2 integration.
- This ensures safe, consistent, and repeatable deployments.
