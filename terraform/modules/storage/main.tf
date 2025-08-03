# Random suffix for bucket names to ensure uniqueness
resource "random_id" "bucket_suffix" {
  byte_length = 4
}

# Data Storage Bucket
resource "google_storage_bucket" "data_bucket" {
  name     = "${var.project_id}-${var.environment}-mlops-data-${random_id.bucket_suffix.hex}"
  location = var.storage_location
  
  uniform_bucket_level_access = true
  public_access_prevention   = "enforced"
  
  versioning {
    enabled = true
  }
  
  lifecycle_rule {
    condition {
      age = 365
    }
    action {
      type = "Delete"
    }
  }
  
  lifecycle_rule {
    condition {
      age = 30
    }
    action {
      type          = "SetStorageClass"
      storage_class = "NEARLINE"
    }
  }

  labels = {
    environment = var.environment
    purpose     = "data"
    managed_by  = "terraform"
  }
}

# Model Artifacts Bucket
resource "google_storage_bucket" "model_bucket" {
  name     = "${var.project_id}-${var.environment}-mlops-models-${random_id.bucket_suffix.hex}"
  location = var.storage_location
  
  uniform_bucket_level_access = true
  public_access_prevention   = "enforced"
  
  versioning {
    enabled = true
  }
  
  lifecycle_rule {
    condition {
      age = 90
      num_newer_versions = 5
    }
    action {
      type = "Delete"
    }
  }

  labels = {
    environment = var.environment
    purpose     = "models"
    managed_by  = "terraform"
  }
}

# Pipeline Artifacts Bucket
resource "google_storage_bucket" "pipeline_bucket" {
  name     = "${var.project_id}-${var.environment}-mlops-pipelines-${random_id.bucket_suffix.hex}"
  location = var.storage_location
  
  uniform_bucket_level_access = true
  public_access_prevention   = "enforced"
  
  versioning {
    enabled = true
  }
  
  lifecycle_rule {
    condition {
      age = 30
    }
    action {
      type = "Delete"
    }
  }

  labels = {
    environment = var.environment
    purpose     = "pipelines"
    managed_by  = "terraform"
  }
}

# Logs and Monitoring Bucket
resource "google_storage_bucket" "logs_bucket" {
  name     = "${var.project_id}-${var.environment}-mlops-logs-${random_id.bucket_suffix.hex}"
  location = var.storage_location
  
  uniform_bucket_level_access = true
  public_access_prevention   = "enforced"
  
  lifecycle_rule {
    condition {
      age = 90
    }
    action {
      type = "Delete"
    }
  }
  
  lifecycle_rule {
    condition {
      age = 7
    }
    action {
      type          = "SetStorageClass"
      storage_class = "COLDLINE"
    }
  }

  labels = {
    environment = var.environment
    purpose     = "logs"
    managed_by  = "terraform"
  }
}

# Terraform State Bucket (optional)
resource "google_storage_bucket" "terraform_state_bucket" {
  count    = var.create_terraform_state_bucket ? 1 : 0
  name     = "${var.project_id}-${var.environment}-terraform-state-${random_id.bucket_suffix.hex}"
  location = var.storage_location
  
  uniform_bucket_level_access = true
  public_access_prevention   = "enforced"
  
  versioning {
    enabled = true
  }

  labels = {
    environment = var.environment
    purpose     = "terraform-state"
    managed_by  = "terraform"
  }
}

# Data bucket IAM - allow specific service accounts
resource "google_storage_bucket_iam_member" "data_bucket_access" {
  for_each = toset([
    "roles/storage.objectAdmin",
    "roles/storage.legacyBucketReader"
  ])
  
  bucket = google_storage_bucket.data_bucket.name
  role   = each.value
  member = "serviceAccount:${var.vertex_ai_service_account_email}"
  
  depends_on = [google_storage_bucket.data_bucket]
}

# Model bucket IAM
resource "google_storage_bucket_iam_member" "model_bucket_access" {
  for_each = toset([
    "roles/storage.objectAdmin",
    "roles/storage.legacyBucketReader"
  ])
  
  bucket = google_storage_bucket.model_bucket.name
  role   = each.value
  member = "serviceAccount:${var.vertex_ai_service_account_email}"
  
  depends_on = [google_storage_bucket.model_bucket]
}

# Pipeline bucket IAM
resource "google_storage_bucket_iam_member" "pipeline_bucket_access" {
  for_each = toset([
    "roles/storage.objectAdmin",
    "roles/storage.legacyBucketReader"
  ])
  
  bucket = google_storage_bucket.pipeline_bucket.name
  role   = each.value
  member = "serviceAccount:${var.vertex_ai_service_account_email}"
  
  depends_on = [google_storage_bucket.pipeline_bucket]
}
