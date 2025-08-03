# Cloud Build trigger for CI/CD pipeline
resource "google_cloudbuild_trigger" "main_trigger" {
  count       = var.github_repo_url != "" ? 1 : 0
  name        = var.build_trigger_name
  description = "Main CI/CD trigger for ML pipeline in ${var.environment}"
  
  location = var.region
  
  github {
    owner = split("/", split(".com/", var.github_repo_url)[1])[0]
    name  = split("/", split(".com/", var.github_repo_url)[1])[1]
    
    push {
      branch = var.trigger_branch
    }
  }
  
  build {
    step {
      name = "gcr.io/cloud-builders/git"
      args = ["clone", var.github_repo_url, "/workspace"]
    }
    
    step {
      name = "gcr.io/cloud-builders/docker"
      args = [
        "build",
        "-t", "${var.region}-docker.pkg.dev/${var.project_id}/${var.environment}-docker/ml-pipeline:$BUILD_ID",
        "-t", "${var.region}-docker.pkg.dev/${var.project_id}/${var.environment}-docker/ml-pipeline:latest",
        "."
      ]
    }
    
    step {
      name = "gcr.io/cloud-builders/docker"
      args = [
        "push",
        "${var.region}-docker.pkg.dev/${var.project_id}/${var.environment}-docker/ml-pipeline:$BUILD_ID"
      ]
    }
    
    step {
      name = "gcr.io/cloud-builders/docker"
      args = [
        "push",
        "${var.region}-docker.pkg.dev/${var.project_id}/${var.environment}-docker/ml-pipeline:latest"
      ]
    }
    
    step {
      name = "gcr.io/cloud-builders/gcloud"
      args = [
        "ai", "custom-jobs", "create",
        "--region=${var.region}",
        "--display-name=pipeline-${var.environment}-$BUILD_ID",
        "--config=pipeline-config.yaml"
      ]
    }
    
    options {
      logging = "CLOUD_LOGGING_ONLY"
      machine_type = "E2_STANDARD_4"
    }
    
    timeout = "1800s"
  }
  
  service_account = var.service_account_email
  
  tags = [var.environment, "ml-pipeline"]
}

# Cloud Build trigger for model training
resource "google_cloudbuild_trigger" "training_trigger" {
  count       = var.enable_training_trigger ? 1 : 0
  name        = "${var.environment}-model-training"
  description = "Trigger for model training pipeline in ${var.environment}"
  
  location = var.region
  
  webhook_config {
    secret = google_secret_manager_secret_version.webhook_secret[0].secret_data
  }
  
  build {
    step {
      name = "gcr.io/cloud-builders/gcloud"
      args = [
        "ai", "custom-jobs", "create",
        "--region=${var.region}",
        "--display-name=training-${var.environment}-$BUILD_ID",
        "--config=training-config.yaml"
      ]
    }
    
    step {
      name = "gcr.io/cloud-builders/gcloud"
      args = [
        "ai", "models", "upload",
        "--region=${var.region}",
        "--display-name=model-${var.environment}-$BUILD_ID",
        "--artifact-uri=gs://${var.model_bucket_name}/models/$BUILD_ID"
      ]
    }
    
    options {
      logging = "CLOUD_LOGGING_ONLY"
    }
    
    timeout = "3600s"
  }
  
  service_account = var.service_account_email
  
  tags = [var.environment, "model-training"]
}

# Cloud Build trigger for model deployment
resource "google_cloudbuild_trigger" "deployment_trigger" {
  count       = var.enable_deployment_trigger ? 1 : 0
  name        = "${var.environment}-model-deployment"
  description = "Trigger for model deployment in ${var.environment}"
  
  location = var.region
  
  webhook_config {
    secret = google_secret_manager_secret_version.deployment_webhook_secret[0].secret_data
  }
  
  build {
    step {
      name = "gcr.io/cloud-builders/gcloud"
      args = [
        "ai", "endpoints", "create",
        "--region=${var.region}",
        "--display-name=endpoint-${var.environment}-$BUILD_ID"
      ]
    }
    
    step {
      name = "gcr.io/cloud-builders/gcloud"
      args = [
        "ai", "endpoints", "deploy-model",
        "$_ENDPOINT_ID",
        "--region=${var.region}",
        "--model=$_MODEL_ID",
        "--display-name=deployment-${var.environment}-$BUILD_ID",
        "--traffic-split=0=100"
      ]
    }
    
    options {
      logging = "CLOUD_LOGGING_ONLY"
    }
    
    timeout = "1800s"
  }
  
  service_account = var.service_account_email
  
  tags = [var.environment, "model-deployment"]
}

# Secret for webhook authentication
resource "google_secret_manager_secret" "webhook_secret" {
  count     = var.enable_training_trigger ? 1 : 0
  secret_id = "${var.environment}-training-webhook-secret"
  
  labels = {
    environment = var.environment
    purpose     = "webhook-auth"
  }
  
  replication {
    automatic = true
  }
}

resource "google_secret_manager_secret_version" "webhook_secret" {
  count       = var.enable_training_trigger ? 1 : 0
  secret      = google_secret_manager_secret.webhook_secret[0].id
  secret_data = random_password.webhook_secret[0].result
}

resource "random_password" "webhook_secret" {
  count   = var.enable_training_trigger ? 1 : 0
  length  = 32
  special = true
}

# Secret for deployment webhook authentication
resource "google_secret_manager_secret" "deployment_webhook_secret" {
  count     = var.enable_deployment_trigger ? 1 : 0
  secret_id = "${var.environment}-deployment-webhook-secret"
  
  labels = {
    environment = var.environment
    purpose     = "webhook-auth"
  }
  
  replication {
    automatic = true
  }
}

resource "google_secret_manager_secret_version" "deployment_webhook_secret" {
  count       = var.enable_deployment_trigger ? 1 : 0
  secret      = google_secret_manager_secret.deployment_webhook_secret[0].id
  secret_data = random_password.deployment_webhook_secret[0].result
}

resource "random_password" "deployment_webhook_secret" {
  count   = var.enable_deployment_trigger ? 1 : 0
  length  = 32
  special = true
}

# Cloud Build worker pool for private builds
resource "google_cloudbuild_worker_pool" "private_pool" {
  count        = var.enable_private_pool ? 1 : 0
  name         = "${var.environment}-private-pool"
  location     = var.region
  display_name = "Private worker pool for ${var.environment}"
  
  worker_config {
    machine_type = "e2-standard-4"
    disk_size_gb = 100
  }
  
  network_config {
    peered_network = "projects/${var.project_id}/global/networks/${var.vpc_name}"
  }
  
  annotations = {
    environment = var.environment
  }
}

# IAM binding for Cloud Build service account to access secrets
resource "google_secret_manager_secret_iam_member" "webhook_secret_access" {
  count     = var.enable_training_trigger ? 1 : 0
  secret_id = google_secret_manager_secret.webhook_secret[0].secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${var.service_account_email}"
}

resource "google_secret_manager_secret_iam_member" "deployment_webhook_secret_access" {
  count     = var.enable_deployment_trigger ? 1 : 0
  secret_id = google_secret_manager_secret.deployment_webhook_secret[0].secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${var.service_account_email}"
}
