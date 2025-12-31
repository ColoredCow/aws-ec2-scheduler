# Google Chat Setup

This document explains how to configure a Google Chat channel for Lambda notifications.

---

## 1. Create a Google Chat Webhook

1. Open your Google Chat room
2. Click **Configure Webhooks**
3. Add a new webhook
4. Copy the generated **Webhook URL**, e.g.: https://chat.googleapis.com/v1/spaces/AAA.../messages?key=xxx&token=yyy 


## 2. Add Webhook to Terraform

1. Edit `envs/common.tfvars`:

```hcl
google_chat_webhook = "https://chat.googleapis.com/v1/spaces/AAA.../messages?key=xxx&token=yyy"
```

2. Reference the variable in Lambda environment variables (lambda.tf):
```bash
environment {
  variables = {
    GOOGLE_CHAT_WEBHOOK = var.google_chat_webhook
    ...
  }
}
```

## 3. Test Notifications

1. Create a payload file payload.json:
```json
{
  "action": "start"
}
```
2. Invoke Lambda manually:
```bash
aws lambda invoke \
  --function-name ec2-office-hours-scheduler \
  --payload file://payload.json \
  response.json \
  --profile coloredcow
```

3. Check the Google Chat room for messages.

## 4. Notes

- No IAM permissions are needed for Google Chat (HTTP POST only)
- The Lambda will log errors if the webhook URL is missing or invalid