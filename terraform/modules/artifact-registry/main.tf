# Docker repository for container images
resource "google_artifact_registry_repository" "docker_repo" {
  location      = var.region
  repository_id = "${var.environment}-docker"
  description   = "Docker repository for ML containers in ${var.environment}"
  format        = "DOCKER"

  labels = {
    environment = var.environment
    purpose     = "ml-containers"
    managed_by  = "terraform"
  }

  cleanup_policies {
    id     = "delete-old-images"
    action = "DELETE"
    
    condition {
      tag_state  = "TAGGED"
      tag_prefixes = ["latest", "v"]
      older_than = "2592000s" # 30 days
    }
  }

  cleanup_policies {
    id     = "keep-latest-versions"
    action = "KEEP"
    
    most_recent_versions {
      keep_count = 10
    }
  }
}

# Python repository for Python packages
resource "google_artifact_registry_repository" "python_repo" {
  location      = var.region
  repository_id = "${var.environment}-python"
  description   = "Python repository for ML packages in ${var.environment}"
  format        = "PYTHON"

  labels = {
    environment = var.environment
    purpose     = "ml-packages"
    managed_by  = "terraform"
  }

  cleanup_policies {
    id     = "delete-old-packages"
    action = "DELETE"
    
    condition {
      tag_state  = "TAGGED"
      older_than = "5184000s" # 60 days
    }
  }
}

# Maven repository for Java packages (if needed)
resource "google_artifact_registry_repository" "maven_repo" {
  count         = var.enable_maven_repo ? 1 : 0
  location      = var.region
  repository_id = "${var.environment}-maven"
  description   = "Maven repository for Java ML packages in ${var.environment}"
  format        = "MAVEN"

  labels = {
    environment = var.environment
    purpose     = "java-packages"
    managed_by  = "terraform"
  }
}

# IAM policy for Docker repository
resource "google_artifact_registry_repository_iam_member" "docker_repo_readers" {
  for_each = toset(var.docker_readers)
  
  project    = var.project_id
  location   = google_artifact_registry_repository.docker_repo.location
  repository = google_artifact_registry_repository.docker_repo.name
  role       = "roles/artifactregistry.reader"
  member     = each.value
}

resource "google_artifact_registry_repository_iam_member" "docker_repo_writers" {
  for_each = toset(var.docker_writers)
  
  project    = var.project_id
  location   = google_artifact_registry_repository.docker_repo.location
  repository = google_artifact_registry_repository.docker_repo.name
  role       = "roles/artifactregistry.writer"
  member     = each.value
}

# IAM policy for Python repository
resource "google_artifact_registry_repository_iam_member" "python_repo_readers" {
  for_each = toset(var.python_readers)
  
  project    = var.project_id
  location   = google_artifact_registry_repository.python_repo.location
  repository = google_artifact_registry_repository.python_repo.name
  role       = "roles/artifactregistry.reader"
  member     = each.value
}

resource "google_artifact_registry_repository_iam_member" "python_repo_writers" {
  for_each = toset(var.python_writers)
  
  project    = var.project_id
  location   = google_artifact_registry_repository.python_repo.location
  repository = google_artifact_registry_repository.python_repo.name
  role       = "roles/artifactregistry.writer"
  member     = each.value
}

# Service account for Artifact Registry operations
resource "google_service_account" "artifact_registry_sa" {
  account_id   = "${var.environment}-artifact-registry-sa"
  display_name = "Artifact Registry Service Account - ${var.environment}"
  description  = "Service account for Artifact Registry operations in ${var.environment}"
}

# IAM bindings for the service account
resource "google_project_iam_member" "artifact_registry_sa_permissions" {
  for_each = toset([
    "roles/artifactregistry.admin",
    "roles/storage.admin"
  ])

  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.artifact_registry_sa.email}"
}

# Create service account key for CI/CD access
resource "google_service_account_key" "artifact_registry_key" {
  service_account_id = google_service_account.artifact_registry_sa.name
  public_key_type    = "TYPE_X509_PEM_FILE"
}
