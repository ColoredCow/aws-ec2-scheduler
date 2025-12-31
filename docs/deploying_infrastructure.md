## **docs/deploying_infrastructure.md**

# Deploying the Infrastructure

### 1. Build Lambda package (optional)
- If we are going to add any dependency in lambda/requirements.txt to extend functionality

```bash
./scripts/build_lambda.sh
```


###  2. Deploy with Terraform
```bash
./scripts/deploy.sh
```

### 3. Test Lambda manually

- Create a payload file payload.json:

```json
{
  "action": "start"
}
```

- Invoke Lambda:
```bash
aws lambda invoke \
  --function-name ec2-office-hours-scheduler \
  --cli-binary-format raw-in-base64-out \
  --payload file://payload.json \
  response.json \
  --profile coloredcow
```

- Check Google Chat notifications for confirmation