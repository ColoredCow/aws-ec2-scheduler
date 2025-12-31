resource "aws_cloudwatch_event_rule" "start_rule" {
  name                = "ec2-office-hours-start"
  description         = "Starts EC2 instances tagged AutoSchedule=OfficeHours"
  schedule_expression = local.start_cron
  tags                = var.tags
}

resource "aws_cloudwatch_event_target" "start_target" {
  rule      = aws_cloudwatch_event_rule.start_rule.name
  target_id = "start-ec2"
  arn       = aws_lambda_function.ec2_scheduler.arn
  input     = jsonencode({ action = "start" })

  retry_policy {
    maximum_event_age_in_seconds = 3600
    maximum_retry_attempts       = 2
  }
}

resource "aws_lambda_permission" "allow_eventbridge_start" {
  statement_id  = "AllowEventBridgeStart"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.ec2_scheduler.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.start_rule.arn

  # Ensures clean destroy order
  depends_on = [
    aws_cloudwatch_event_target.start_target
  ]
}

resource "aws_cloudwatch_event_rule" "stop_rule" {
  name                = "ec2-office-hours-stop"
  description         = "Stops EC2 instances tagged AutoSchedule=OfficeHours"
  schedule_expression = local.stop_cron
  tags                = var.tags
}

resource "aws_cloudwatch_event_target" "stop_target" {
  rule      = aws_cloudwatch_event_rule.stop_rule.name
  target_id = "stop-ec2"
  arn       = aws_lambda_function.ec2_scheduler.arn
  input     = jsonencode({ action = "stop" })

  retry_policy {
    maximum_event_age_in_seconds = 3600
    maximum_retry_attempts       = 2
  }
}

resource "aws_lambda_permission" "allow_eventbridge_stop" {
  statement_id  = "AllowEventBridgeStop"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.ec2_scheduler.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.stop_rule.arn

  # Ensures clean destroy order
  depends_on = [
    aws_cloudwatch_event_target.stop_target
  ]
}
