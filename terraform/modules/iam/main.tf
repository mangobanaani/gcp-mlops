# Vertex AI Service Account
resource "google_service_account" "vertex_ai_sa" {
  account_id   = "${var.environment}-vertex-ai-sa"
  display_name = "Vertex AI Service Account - ${var.environment}"
  description  = "Service account for Vertex AI operations in ${var.environment}"
}

# Cloud Build Service Account
resource "google_service_account" "cloud_build_sa" {
  account_id   = "${var.environment}-cloud-build-sa"
  display_name = "Cloud Build Service Account - ${var.environment}"
  description  = "Service account for Cloud Build operations in ${var.environment}"
}

# ML Training Service Account
resource "google_service_account" "ml_training_sa" {
  account_id   = "${var.environment}-ml-training-sa"
  display_name = "ML Training Service Account - ${var.environment}"
  description  = "Service account for ML training jobs in ${var.environment}"
}

# ML Serving Service Account
resource "google_service_account" "ml_serving_sa" {
  account_id   = "${var.environment}-ml-serving-sa"
  display_name = "ML Serving Service Account - ${var.environment}"
  description  = "Service account for ML model serving in ${var.environment}"
}

# Vertex AI Service Account IAM Bindings
resource "google_project_iam_member" "vertex_ai_permissions" {
  for_each = toset([
    "roles/aiplatform.admin",
    "roles/storage.admin",
    "roles/bigquery.admin",
    "roles/artifactregistry.reader",
    "roles/logging.logWriter",
    "roles/monitoring.metricWriter"
  ])

  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.vertex_ai_sa.email}"
}

# Cloud Build Service Account IAM Bindings
resource "google_project_iam_member" "cloud_build_permissions" {
  for_each = toset([
    "roles/cloudbuild.builds.builder",
    "roles/container.developer",
    "roles/artifactregistry.writer",
    "roles/storage.admin",
    "roles/aiplatform.admin",
    "roles/iam.serviceAccountUser",
    "roles/compute.instanceAdmin.v1"
  ])

  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.cloud_build_sa.email}"
}

# ML Training Service Account IAM Bindings
resource "google_project_iam_member" "ml_training_permissions" {
  for_each = toset([
    "roles/aiplatform.user",
    "roles/storage.objectAdmin",
    "roles/bigquery.jobUser",
    "roles/bigquery.dataEditor",
    "roles/artifactregistry.reader",
    "roles/logging.logWriter",
    "roles/monitoring.metricWriter"
  ])

  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.ml_training_sa.email}"
}

# ML Serving Service Account IAM Bindings
resource "google_project_iam_member" "ml_serving_permissions" {
  for_each = toset([
    "roles/aiplatform.user",
    "roles/storage.objectViewer",
    "roles/artifactregistry.reader",
    "roles/logging.logWriter",
    "roles/monitoring.metricWriter"
  ])

  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.ml_serving_sa.email}"
}

# Custom IAM Role for ML Pipeline Operations
resource "google_project_iam_custom_role" "ml_pipeline_role" {
  role_id     = "${var.environment}_ml_pipeline_operator"
  title       = "ML Pipeline Operator - ${var.environment}"
  description = "Custom role for ML pipeline operations in ${var.environment}"
  
  permissions = [
    "aiplatform.artifacts.create",
    "aiplatform.artifacts.get",
    "aiplatform.artifacts.list",
    "aiplatform.artifacts.update",
    "aiplatform.contexts.create",
    "aiplatform.contexts.get",
    "aiplatform.contexts.list",
    "aiplatform.contexts.update",
    "aiplatform.executions.create",
    "aiplatform.executions.get",
    "aiplatform.executions.list",
    "aiplatform.executions.update",
    "aiplatform.metadataStores.get",
    "aiplatform.metadataStores.list",
    "aiplatform.pipelineJobs.create",
    "aiplatform.pipelineJobs.get",
    "aiplatform.pipelineJobs.list",
    "aiplatform.pipelineJobs.cancel",
    "storage.objects.create",
    "storage.objects.delete",
    "storage.objects.get",
    "storage.objects.list",
    "storage.objects.update"
  ]
}

# Bind custom role to Vertex AI service account
resource "google_project_iam_member" "vertex_ai_custom_role" {
  project = var.project_id
  role    = google_project_iam_custom_role.ml_pipeline_role.id
  member  = "serviceAccount:${google_service_account.vertex_ai_sa.email}"
}
