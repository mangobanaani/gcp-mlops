variable "project_id" {
  description = "The GCP project ID"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "enable_monitoring" {
  description = "Enable Cloud Monitoring alerts and dashboards"
  type        = bool
  default     = true
}

variable "enable_logging" {
  description = "Enable Cloud Logging metrics"
  type        = bool
  default     = true
}

variable "notification_emails" {
  description = "List of email addresses for alerts"
  type        = list(string)
  default     = []
}

variable "slack_webhook_url" {
  description = "Slack webhook URL for notifications"
  type        = string
  default     = ""
}

variable "slack_channel_name" {
  description = "Slack channel name for notifications"
  type        = string
  default     = "#ml-alerts"
}

variable "accuracy_threshold" {
  description = "Minimum acceptable model accuracy"
  type        = number
  default     = 0.8
}

variable "drift_threshold" {
  description = "Data drift threshold for alerts"
  type        = number
  default     = 0.1
}

variable "latency_threshold_ms" {
  description = "Maximum acceptable prediction latency in milliseconds"
  type        = number
  default     = 1000
}
