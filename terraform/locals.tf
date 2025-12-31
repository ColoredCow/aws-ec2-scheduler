locals {
  start_cron = "cron(${var.start_min_utc} ${var.start_hour_utc} ? * ${var.schedule_days} *)"
  stop_cron  = "cron(${var.stop_min_utc} ${var.stop_hour_utc} ? * ${var.schedule_days} *)"
}
