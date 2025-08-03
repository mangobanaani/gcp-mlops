output "vertex_ai_service_account_email" {
  description = "Email of the Vertex AI service account"
  value       = google_service_account.vertex_ai_sa.email
}

output "cloud_build_service_account_email" {
  description = "Email of the Cloud Build service account"
  value       = google_service_account.cloud_build_sa.email
}

output "ml_training_service_account_email" {
  description = "Email of the ML training service account"
  value       = google_service_account.ml_training_sa.email
}

output "ml_serving_service_account_email" {
  description = "Email of the ML serving service account"
  value       = google_service_account.ml_serving_sa.email
}

output "ml_pipeline_custom_role_id" {
  description = "ID of the custom ML pipeline role"
  value       = google_project_iam_custom_role.ml_pipeline_role.id
}
