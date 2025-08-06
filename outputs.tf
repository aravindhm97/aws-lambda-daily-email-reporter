output "lambda_function_name" {
  value = aws_lambda_function.daily_reporter.function_name
}

output "lambda_role_arn" {
  value = aws_iam_role.lambda_exec.arn
}

output "ses_region" {
  value = "ap-south-1"
}
