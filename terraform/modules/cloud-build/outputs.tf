output "build_trigger_id" {
  description = "ID of the main build trigger"
  value       = var.github_repo_url != "" ? google_cloudbuild_trigger.main_trigger[0].id : ""
}

output "build_trigger_name" {
  description = "Name of the main build trigger"
  value       = var.github_repo_url != "" ? google_cloudbuild_trigger.main_trigger[0].name : ""
}

output "training_trigger_id" {
  description = "ID of the training trigger"
  value       = var.enable_training_trigger ? google_cloudbuild_trigger.training_trigger[0].id : ""
}

output "deployment_trigger_id" {
  description = "ID of the deployment trigger"
  value       = var.enable_deployment_trigger ? google_cloudbuild_trigger.deployment_trigger[0].id : ""
}

output "private_worker_pool_id" {
  description = "ID of the private worker pool"
  value       = var.enable_private_pool ? google_cloudbuild_worker_pool.private_pool[0].id : ""
}

output "training_webhook_url" {
  description = "Webhook URL for training trigger"
  value       = var.enable_training_trigger ? google_cloudbuild_trigger.training_trigger[0].webhook_config[0].secret : ""
  sensitive   = true
}

output "deployment_webhook_url" {
  description = "Webhook URL for deployment trigger"
  value       = var.enable_deployment_trigger ? google_cloudbuild_trigger.deployment_trigger[0].webhook_config[0].secret : ""
  sensitive   = true
}
