# variables.tf
# Input variables for the ETL-to-Email Bot

variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "ap-south-1"
}

variable "lambda_function_name" {
  description = "Name of the Lambda function"
  type        = string
  default     = "daily-summary-reporter"
}

variable "sender_email" {
  description = "Email address of the sender (must be verified in SES)"
  type        = string
  default     = "aravindhkumarm.1997@gmail.com"
  validation {
    condition     = can(regex("^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$", var.sender_email))
    error_message = "Sender email must be a valid email address."
  }
}

variable "recipient_emails" {
  description = "List of email recipients (must be verified in SES)"
  type        = list(string)
  default = [
    "makmr96@gmail.com",
    "aravindhkumarm.1997@gmail.com"
  ]
  validation {
    condition     = length(var.recipient_emails) > 0 && alltrue([for email in var.recipient_emails : can(regex("^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$", email))])
    error_message = "Each recipient email must be valid and non-empty."
  }
}

variable "github_username" {
  description = "GitHub username to generate report for"
  type        = string
  default     = "aravindhm97"
}

variable "report_frequency" {
  description = "Frequency: 'daily' or 'weekly'"
  type        = string
  default     = "weekly"
  validation {
    condition     = contains(["daily", "weekly"], var.report_frequency)
    error_message = "Must be 'daily' or 'weekly'"
  }
}

variable "report_hour_utc" {
  description = "Hour (UTC) to trigger the report (0–23)"
  type        = number
  default     = 7
  validation {
    condition     = var.report_hour_utc >= 0 && var.report_hour_utc <= 23
    error_message = "Hour must be between 0 and 23"
  }
}

variable "display_timezone" {
  description = "Timezone for display in email (e.g., 'Asia/Kolkata')"
  type        = string
  default     = "Asia/Kolkata"
}

variable "display_date_format" {
  description = "Date format for display (Python strftime)"
  type        = string
  default     = "%B %d, %Y"
}
