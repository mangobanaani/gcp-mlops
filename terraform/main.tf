terraform {
  required_version = ">= 1.5.0"
  
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
    google-beta = {
      source  = "hashicorp/google-beta"
      version = "~> 5.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.23"
    }
  }

  # Uncomment and configure for remote state
  # backend "gcs" {
  #   bucket = var.terraform_state_bucket
  #   prefix = "terraform/state"
  # }
}

provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}

provider "google-beta" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}

# Enable required APIs
resource "google_project_service" "required_apis" {
  for_each = toset([
    "compute.googleapis.com",
    "container.googleapis.com",
    "cloudbuild.googleapis.com",
    "aiplatform.googleapis.com",
    "bigquery.googleapis.com",
    "storage.googleapis.com",
    "monitoring.googleapis.com",
    "logging.googleapis.com",
    "cloudfunctions.googleapis.com",
    "cloudresourcemanager.googleapis.com",
    "iam.googleapis.com",
    "artifactregistry.googleapis.com",
    "secretmanager.googleapis.com",
    "cloudkms.googleapis.com"
  ])

  service = each.value
  project = var.project_id

  disable_dependent_services = false
  disable_on_destroy        = false
}

# Data sources
data "google_client_config" "default" {}

# Networking Module
module "networking" {
  source = "./modules/networking"
  
  project_id    = var.project_id
  region        = var.region
  environment   = var.environment
  vpc_cidr      = var.vpc_cidr
  subnet_cidr   = var.subnet_cidr
  pod_cidr      = var.pod_cidr
  service_cidr  = var.service_cidr
  
  depends_on = [google_project_service.required_apis]
}

# IAM Module
module "iam" {
  source = "./modules/iam"
  
  project_id  = var.project_id
  environment = var.environment
  
  depends_on = [google_project_service.required_apis]
}

# Storage Module
module "storage" {
  source = "./modules/storage"
  
  project_id                        = var.project_id
  region                           = var.region
  environment                      = var.environment
  storage_location                 = var.storage_location
  vertex_ai_service_account_email  = module.iam.vertex_ai_service_account_email
  
  depends_on = [google_project_service.required_apis, module.iam]
}

# BigQuery Module
module "bigquery" {
  source = "./modules/bigquery"
  
  project_id                       = var.project_id
  environment                      = var.environment
  bq_dataset_location             = var.bq_dataset_location
  vertex_ai_service_account_email = module.iam.vertex_ai_service_account_email
  kms_key_name                    = module.security.kms_key_id
  
  depends_on = [google_project_service.required_apis, module.iam, module.security]
}

# GKE Module
module "gke" {
  source = "./modules/gke"
  
  project_id         = var.project_id
  region             = var.region
  zone               = var.zone
  environment        = var.environment
  vpc_name           = module.networking.vpc_name
  subnet_name        = module.networking.subnet_name
  pod_cidr           = var.pod_cidr
  service_cidr       = var.service_cidr
  pod_cidr_name      = module.networking.pod_cidr_name
  service_cidr_name  = module.networking.service_cidr_name
  node_count         = var.gke_node_count
  node_type          = var.gke_node_type
  disk_size          = var.gke_disk_size
  
  depends_on = [module.networking]
}

# Vertex AI Module
module "vertex_ai" {
  source = "./modules/vertex-ai"
  
  project_id                = var.project_id
  region                    = var.vertex_ai_region
  zone                      = var.zone
  environment               = var.environment
  service_account_email     = module.iam.vertex_ai_service_account_email
  model_bucket_name         = module.storage.model_bucket_name
  vpc_name                  = module.networking.vpc_name
  subnet_name               = module.networking.subnet_name
  kms_key_name              = module.security.kms_key_id
  
  depends_on = [module.iam, module.storage, module.networking, module.security]
}

# Artifact Registry Module
module "artifact_registry" {
  source = "./modules/artifact-registry"
  
  project_id  = var.project_id
  region      = var.region
  environment = var.environment
  
  depends_on = [google_project_service.required_apis]
}

# Cloud Build Module
module "cloud_build" {
  source = "./modules/cloud-build"
  
  project_id                = var.project_id
  region                    = var.region
  environment               = var.environment
  github_repo_url           = var.github_repo_url
  build_trigger_name        = var.build_trigger_name
  service_account_email     = module.iam.cloud_build_service_account_email
  vpc_name                  = module.networking.vpc_name
  model_bucket_name         = module.storage.model_bucket_name
  
  depends_on = [module.iam, module.artifact_registry, module.networking, module.storage]
}

# Monitoring Module
module "monitoring" {
  source = "./modules/monitoring"
  
  project_id        = var.project_id
  environment       = var.environment
  enable_monitoring = var.enable_monitoring
  enable_logging    = var.enable_logging
  
  depends_on = [google_project_service.required_apis]
}

# Security Module
module "security" {
  source = "./modules/security"
  
  project_id         = var.project_id
  region             = var.region
  environment        = var.environment
  gke_cluster_name   = module.gke.cluster_name
  
  depends_on = [google_project_service.required_apis, module.gke]
}
