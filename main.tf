# main.tf
# ETL-to-Email Bot: Daily/Weekly Summary Reporter
# Fully modular, supports multiple recipients and frequency toggle

provider "aws" {
  region = var.aws_region
}

locals {
  cron_expressions = {
    daily  = "cron(0 ${var.report_hour_utc} * * ? *)"
    weekly = "cron(0 ${var.report_hour_utc} ? * MON *)"
  }
  schedule_expression = local.cron_expressions[var.report_frequency]
}

resource "aws_lambda_function" "daily_reporter" {
  filename         = "lambda_function.zip"
  function_name    = var.lambda_function_name
  role             = aws_iam_role.lambda_exec.arn
  handler          = "lambda_function.lambda_handler"
  runtime          = "python3.12"
  timeout          = 30
  publish          = true

  source_code_hash = filebase64sha256("lambda_function.zip")

  environment {
    variables = {
      RECIPIENT_EMAILS     = join(",", var.recipient_emails)
      SENDER_EMAIL         = var.sender_email
      GITHUB_USERNAME      = var.github_username
      REPORT_FREQUENCY     = var.report_frequency
      DISPLAY_TIMEZONE     = var.display_timezone
      DISPLAY_DATE_FORMAT  = var.display_date_format
    }
  }
}

resource "aws_iam_role" "lambda_exec" {
  name = "lambda-exec-role-daily-reporter"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_ses" {
  role       = aws_iam_role.lambda_exec.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSESFullAccess"
}

resource "aws_iam_role_policy_attachment" "lambda_logs" {
  role       = aws_iam_role.lambda_exec.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchLogsFullAccess"
}

resource "aws_cloudwatch_event_rule" "daily_trigger" {
  name                = "report-trigger-${var.report_frequency}"
  description         = "Triggers ${var.report_frequency} summary email"
  schedule_expression = local.schedule_expression
}

resource "aws_cloudwatch_event_target" "lambda_target" {
  rule      = aws_cloudwatch_event_rule.daily_trigger.name
  target_id = "lambda-daily-report"
  arn       = aws_lambda_function.daily_reporter.arn
}

resource "aws_lambda_permission" "allow_eventbridge" {
  statement_id  = "AllowExecutionFromEventBridge"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.daily_reporter.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.daily_trigger.arn
}
