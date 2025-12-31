import boto3
import logging
import os
import json
import urllib3

# Logger setup
logger = logging.getLogger()
logger.setLevel(logging.INFO)

# AWS EC2 client
ec2 = boto3.client("ec2")

# HTTP client for Google Chat
http = urllib3.PoolManager()

# Environment variables from Terraform Lambda environment
SCHEDULE_TAG_KEY = os.getenv("SCHEDULE_TAG_KEY", "AutoSchedule")
SCHEDULE_TAG_VALUE = os.getenv("SCHEDULE_TAG_VALUE", "OfficeHours")
SKIP_ENVIRONMENT = os.getenv("SKIP_ENVIRONMENT", "prod")
GOOGLE_CHAT_WEBHOOK = os.getenv("GOOGLE_CHAT_WEBHOOK")


def send_google_chat_message(message):
    """
    Send a message to Google Chat via webhook
    """
    if not GOOGLE_CHAT_WEBHOOK:
        logger.warning("No Google Chat webhook URL provided")
        return

    payload = {"text": message}
    encoded_data = json.dumps(payload).encode("utf-8")
    try:
        resp = http.request(
            "POST",
            GOOGLE_CHAT_WEBHOOK,
            body=encoded_data,
            headers={"Content-Type": "application/json"},
        )
        logger.info(f"Google Chat message sent, status: {resp.status}")
    except Exception as e:
        logger.error(f"Failed to send Google Chat message: {e}")


def lambda_handler(event, context):
    action = event.get("action")
    if action not in ["start", "stop"]:
        logger.warning(f"Invalid action: {action}")
        return

    # Filter for instances based on tags and states
    filters = [
        {"Name": f"tag:{SCHEDULE_TAG_KEY}", "Values": [SCHEDULE_TAG_VALUE]},
        {"Name": "instance-state-name", "Values": ["running", "stopped"]},
    ]

    response = ec2.describe_instances(Filters=filters)

    instance_ids = []
    instance_names = []

    for reservation in response["Reservations"]:
        for instance in reservation["Instances"]:
            tags = {t["Key"]: t["Value"] for t in instance.get("Tags", [])}
            # Skip prod environment
            if tags.get("Environment") == SKIP_ENVIRONMENT:
                logger.info(f"Skipping prod instance {instance['InstanceId']}")
                continue

            instance_ids.append(instance["InstanceId"])
            instance_names.append(tags.get("Name", instance["InstanceId"]))

    if not instance_ids:
        logger.info("No eligible instances found")
        send_google_chat_message(
            f"No EC2 instances found for {SCHEDULE_TAG_KEY}={SCHEDULE_TAG_VALUE} to {action}."
        )
        return

    # Perform start/stop
    if action == "start":
        ec2.start_instances(InstanceIds=instance_ids)
        logger.info(f"START executed for {instance_ids}")
    elif action == "stop":
        ec2.stop_instances(InstanceIds=instance_ids)
        logger.info(f"STOP executed for {instance_ids}")

    # Send Google Chat notification
    send_google_chat_message(
        f"EC2 instances {action}ed: {', '.join(instance_names)}"
    )
