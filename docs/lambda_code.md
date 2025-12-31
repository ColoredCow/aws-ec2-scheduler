# Lambda Function Code

File: `lambda/ec2_scheduler.py`

This Lambda handles the start/stop of EC2 instances tagged with `AutoSchedule=OfficeHours` and skips production instances. It also sends notifications to Google Chat.

---

## 1. Environment Variables

- `SCHEDULE_TAG_KEY` — Tag key to filter instances
- `SCHEDULE_TAG_VALUE` — Tag value to filter instances
- `SKIP_ENVIRONMENT` — Environment to skip (prod)
- `GOOGLE_CHAT_WEBHOOK` — Google Chat webhook URL

---

## 2. Logic

1. Read `action` from the event payload (`start` or `stop`)
2. Filter instances using `describe_instances` based on:
   - Tag key/value
   - Instance state (`running` or `stopped`)
3. Skip instances where `Environment == SKIP_ENVIRONMENT`
4. Execute start/stop on eligible instances
5. Log actions to CloudWatch
6. Send Google Chat notification with instance names

---

## 3. Example Event Payload

```json
{
  "action": "start"
}
```

##  4. Google Chat Notification

- Message format: EC2 instances started: MyInstance1, MyInstance2
- Handles both start and stop actions
- Sends notification even if no eligible instances are found