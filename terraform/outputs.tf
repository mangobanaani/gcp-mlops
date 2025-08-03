# Network Outputs
output "vpc_name" {
  description = "Name of the VPC"
  value       = module.networking.vpc_name
}

output "subnet_name" {
  description = "Name of the subnet"
  value       = module.networking.subnet_name
}

output "vpc_self_link" {
  description = "Self link of the VPC"
  value       = module.networking.vpc_self_link
}

# GKE Outputs
output "gke_cluster_name" {
  description = "Name of the GKE cluster"
  value       = module.gke.cluster_name
}

output "gke_cluster_endpoint" {
  description = "Endpoint of the GKE cluster"
  value       = module.gke.cluster_endpoint
  sensitive   = true
}

output "gke_cluster_ca_certificate" {
  description = "CA certificate of the GKE cluster"
  value       = module.gke.cluster_ca_certificate
  sensitive   = true
}

# Storage Outputs
output "data_bucket_name" {
  description = "Name of the data storage bucket"
  value       = module.storage.data_bucket_name
}

output "model_bucket_name" {
  description = "Name of the model storage bucket"
  value       = module.storage.model_bucket_name
}

output "pipeline_bucket_name" {
  description = "Name of the pipeline storage bucket"
  value       = module.storage.pipeline_bucket_name
}

# BigQuery Outputs
output "ml_dataset_id" {
  description = "ID of the ML dataset in BigQuery"
  value       = module.bigquery.ml_dataset_id
}

output "feature_store_dataset_id" {
  description = "ID of the feature store dataset in BigQuery"
  value       = module.bigquery.feature_store_dataset_id
}

# Vertex AI Outputs
output "vertex_ai_metadata_store" {
  description = "Vertex AI metadata store"
  value       = module.vertex_ai.metadata_store
}

output "vertex_ai_tensorboard" {
  description = "Vertex AI Tensorboard instance"
  value       = module.vertex_ai.tensorboard_instance
}

# IAM Outputs
output "vertex_ai_service_account_email" {
  description = "Email of the Vertex AI service account"
  value       = module.iam.vertex_ai_service_account_email
}

output "cloud_build_service_account_email" {
  description = "Email of the Cloud Build service account"
  value       = module.iam.cloud_build_service_account_email
}

# Artifact Registry Outputs
output "docker_repository_url" {
  description = "URL of the Docker repository in Artifact Registry"
  value       = module.artifact_registry.docker_repository_url
}

output "python_repository_url" {
  description = "URL of the Python repository in Artifact Registry"
  value       = module.artifact_registry.python_repository_url
}

# Cloud Build Outputs
output "build_trigger_id" {
  description = "ID of the Cloud Build trigger"
  value       = module.cloud_build.build_trigger_id
}

# Security Outputs
output "kms_key_id" {
  description = "ID of the KMS encryption key"
  value       = module.security.kms_key_id
}

# Project Information
output "project_id" {
  description = "The GCP project ID"
  value       = var.project_id
}

output "region" {
  description = "The GCP region"
  value       = var.region
}

output "environment" {
  description = "Environment name"
  value       = var.environment
}
