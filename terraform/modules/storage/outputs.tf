output "data_bucket_name" {
  description = "Name of the data storage bucket"
  value       = google_storage_bucket.data_bucket.name
}

output "data_bucket_url" {
  description = "URL of the data storage bucket"
  value       = google_storage_bucket.data_bucket.url
}

output "model_bucket_name" {
  description = "Name of the model storage bucket"
  value       = google_storage_bucket.model_bucket.name
}

output "model_bucket_url" {
  description = "URL of the model storage bucket"
  value       = google_storage_bucket.model_bucket.url
}

output "pipeline_bucket_name" {
  description = "Name of the pipeline storage bucket"
  value       = google_storage_bucket.pipeline_bucket.name
}

output "pipeline_bucket_url" {
  description = "URL of the pipeline storage bucket"
  value       = google_storage_bucket.pipeline_bucket.url
}

output "logs_bucket_name" {
  description = "Name of the logs storage bucket"
  value       = google_storage_bucket.logs_bucket.name
}

output "terraform_state_bucket_name" {
  description = "Name of the Terraform state bucket"
  value       = var.create_terraform_state_bucket ? google_storage_bucket.terraform_state_bucket[0].name : ""
}
