output "lambda_function_name" {
  value = aws_lambda_function.ec2_scheduler.function_name
}

output "start_schedule" {
  value = aws_cloudwatch_event_rule.start_rule.schedule_expression
}

output "stop_schedule" {
  value = aws_cloudwatch_event_rule.stop_rule.schedule_expression
}
