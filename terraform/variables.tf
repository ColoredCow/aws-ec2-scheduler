variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "schedule_tag_key" {
  description = "Tag key used to identify schedulable EC2 instances"
  type        = string
  default     = "AutoSchedule"
}

variable "schedule_tag_value" {
  description = "Tag value used to identify schedulable EC2 instances"
  type        = string
  default     = "OfficeHours"
}

variable "skip_environment" {
  description = "Environment tag value to skip (e.g. prod)"
  type        = string
  default     = "prod"
}

variable "lambda_function_name" {
  description = "Lambda function name"
  type        = string
  default     = "ec2-office-hours-scheduler"
}

variable "aws_profile" {
  description = "AWS CLI profile to use"
  type        = string
  default     = "default"
}

variable "tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
}

variable "google_chat_webhook" {
  type        = string
  description = "Google Chat webhook URL for notifications"

  validation {
    condition     = can(regex("^https://", var.google_chat_webhook))
    error_message = "google_chat_webhook must be a valid HTTPS URL."
  }
}

variable "s3_bucket" {
  description = "S3 bucket for Terraform state"
  type        = string
  
}

variable "dynamodb_table" {
  description = "table to be used for storing the terraform state"
  type = string
}

variable "s3_key" {
  description = "S3 key for Terraform state"
  type        = string
}

variable "start_hour_utc" {
  type        = number
  description = "Start hour in UTC"
}

variable "start_min_utc" {
  type        = number
  description = "Start minute in UTC"
}

variable "stop_hour_utc" {
  type        = number
  description = "Stop hour in UTC"
}

variable "stop_min_utc" {
  type        = number
  description = "Stop minute in UTC"
}

variable "schedule_days" {
  type        = string
  description = "Days when the scheduler should run (e.g. MON-SAT)"
}
