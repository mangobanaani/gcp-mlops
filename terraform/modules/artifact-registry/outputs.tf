output "docker_repository_url" {
  description = "URL of the Docker repository"
  value       = "${google_artifact_registry_repository.docker_repo.location}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.docker_repo.repository_id}"
}

output "python_repository_url" {
  description = "URL of the Python repository"
  value       = "https://${google_artifact_registry_repository.python_repo.location}-python.pkg.dev/${var.project_id}/${google_artifact_registry_repository.python_repo.repository_id}/"
}

output "maven_repository_url" {
  description = "URL of the Maven repository"
  value       = var.enable_maven_repo ? "https://${google_artifact_registry_repository.maven_repo[0].location}-maven.pkg.dev/${var.project_id}/${google_artifact_registry_repository.maven_repo[0].repository_id}" : ""
}

output "docker_repository_name" {
  description = "Name of the Docker repository"
  value       = google_artifact_registry_repository.docker_repo.name
}

output "python_repository_name" {
  description = "Name of the Python repository"
  value       = google_artifact_registry_repository.python_repo.name
}

output "artifact_registry_service_account_email" {
  description = "Email of the Artifact Registry service account"
  value       = google_service_account.artifact_registry_sa.email
}

output "artifact_registry_service_account_key" {
  description = "Service account key for Artifact Registry"
  value       = google_service_account_key.artifact_registry_key.private_key
  sensitive   = true
}
