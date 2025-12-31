data "archive_file" "lambda_zip" {
  type        = "zip"
  source_dir  = "../lambda"
  output_path = "../build/lambda.zip"
}

resource "aws_lambda_function" "ec2_scheduler" {
  function_name = var.lambda_function_name
  role          = aws_iam_role.lambda_role.arn
  handler       = "ec2_scheduler.lambda_handler"
  runtime       = "python3.12"
  timeout       = 30

  filename         = data.archive_file.lambda_zip.output_path
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256

  environment {
    variables = {
      SCHEDULE_TAG_KEY    = var.schedule_tag_key
      SCHEDULE_TAG_VALUE  = var.schedule_tag_value
      SKIP_ENVIRONMENT    = var.skip_environment
      GOOGLE_CHAT_WEBHOOK = var.google_chat_webhook
    }
  }
}
