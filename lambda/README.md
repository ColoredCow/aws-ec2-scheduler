## EC2 Office Hours Scheduler Lambda

This Lambda function starts and stops EC2 instances based on tags.

### Environment Variables
- `SCHEDULE_TAG_KEY` → Tag key used for scheduling (default: AutoSchedule)
- `SCHEDULE_TAG_VALUE` → Tag value (default: OfficeHours)
- `SKIP_ENVIRONMENT` → Environment tag to skip (default: prod)

### Usage
Invoked by AWS EventBridge with JSON input:
```json
{ "action": "start" }
{ "action": "stop" }
```