output "email_notification_channels" {
  description = "Email notification channel names"
  value       = google_monitoring_notification_channel.email[*].name
}

output "slack_notification_channel" {
  description = "Slack notification channel name"
  value       = var.slack_webhook_url != "" ? google_monitoring_notification_channel.slack[0].name : ""
}

output "model_accuracy_alert_policy" {
  description = "Model accuracy alert policy name"
  value       = var.enable_monitoring ? google_monitoring_alert_policy.model_accuracy_alert[0].name : ""
}

output "data_drift_alert_policy" {
  description = "Data drift alert policy name"
  value       = var.enable_monitoring ? google_monitoring_alert_policy.data_drift_alert[0].name : ""
}

output "prediction_latency_alert_policy" {
  description = "Prediction latency alert policy name"
  value       = var.enable_monitoring ? google_monitoring_alert_policy.prediction_latency_alert[0].name : ""
}

output "pipeline_failure_alert_policy" {
  description = "Pipeline failure alert policy name"
  value       = var.enable_monitoring ? google_monitoring_alert_policy.pipeline_failure_alert[0].name : ""
}

output "ml_dashboard_url" {
  description = "URL of the ML monitoring dashboard"
  value       = var.enable_monitoring ? "https://console.cloud.google.com/monitoring/dashboards/custom/${google_monitoring_dashboard.ml_dashboard[0].id}" : ""
}

output "model_availability_slo" {
  description = "Model availability SLO name"
  value       = var.enable_monitoring ? google_monitoring_slo.model_availability_slo[0].name : ""
}

output "ml_service_id" {
  description = "ML service ID for monitoring"
  value       = var.enable_monitoring ? google_monitoring_service.ml_service[0].service_id : ""
}
