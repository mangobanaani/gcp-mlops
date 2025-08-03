# Vertex AI Metadata Store
resource "google_vertex_ai_metadata_store" "metadata_store" {
  name   = "${var.environment}-metadata-store"
  region = var.region
  
  description = "Metadata store for ML experiments and artifacts in ${var.environment}"
  
  encryption_spec {
    kms_key_name = var.kms_key_name
  }
}

# Vertex AI Tensorboard Instance
resource "google_vertex_ai_tensorboard" "tensorboard" {
  display_name = "${var.environment}-tensorboard"
  region       = var.region
  description  = "Tensorboard instance for ML experiments visualization in ${var.environment}"
  
  labels = {
    environment = var.environment
    purpose     = "ml-experiments"
  }
  
  encryption_spec {
    kms_key_name = var.kms_key_name
  }
}

# Vertex AI Feature Store
resource "google_vertex_ai_featurestore" "featurestore" {
  name   = "${var.environment}-featurestore"
  region = var.region
  
  labels = {
    environment = var.environment
    purpose     = "feature-store"
  }
  
  online_serving_config {
    fixed_node_count = 1
  }
  
  encryption_spec {
    kms_key_name = var.kms_key_name
  }
  
  force_destroy = true
}

# Feature Store Entity Type for user features
resource "google_vertex_ai_featurestore_entitytype" "users" {
  name         = "users"
  featurestore = google_vertex_ai_featurestore.featurestore.id
  
  labels = {
    environment = var.environment
    entity_type = "users"
  }
  
  monitoring_config {
    snapshot_analysis {
      disabled = false
    }
  }
}

# Feature Store Entity Type for items/products
resource "google_vertex_ai_featurestore_entitytype" "items" {
  name         = "items"
  featurestore = google_vertex_ai_featurestore.featurestore.id
  
  labels = {
    environment = var.environment
    entity_type = "items"
  }
  
  monitoring_config {
    snapshot_analysis {
      disabled = false
    }
  }
}

# Example features for users entity
resource "google_vertex_ai_featurestore_entitytype_feature" "user_age" {
  name       = "age"
  entitytype = google_vertex_ai_featurestore_entitytype.users.id
  
  value_type = "INT64"
  
  labels = {
    environment = var.environment
    feature_type = "demographic"
  }
}

resource "google_vertex_ai_featurestore_entitytype_feature" "user_location" {
  name       = "location"
  entitytype = google_vertex_ai_featurestore_entitytype.users.id
  
  value_type = "STRING"
  
  labels = {
    environment = var.environment
    feature_type = "demographic"
  }
}

# Example features for items entity
resource "google_vertex_ai_featurestore_entitytype_feature" "item_category" {
  name       = "category"
  entitytype = google_vertex_ai_featurestore_entitytype.items.id
  
  value_type = "STRING"
  
  labels = {
    environment = var.environment
    feature_type = "categorical"
  }
}

resource "google_vertex_ai_featurestore_entitytype_feature" "item_price" {
  name       = "price"
  entitytype = google_vertex_ai_featurestore_entitytype.items.id
  
  value_type = "DOUBLE"
  
  labels = {
    environment = var.environment
    feature_type = "numerical"
  }
}

# Vertex AI Index for vector search (useful for recommendation systems)
resource "google_vertex_ai_index" "vector_index" {
  region       = var.region
  display_name = "${var.environment}-vector-index"
  description  = "Vector index for similarity search in ${var.environment}"
  
  metadata {
    contents_delta_uri = "gs://${var.model_bucket_name}/index"
    config {
      dimensions                  = 128
      approximate_neighbors_count = 150
      distance_measure_type      = "DOT_PRODUCT_DISTANCE"
      
      algorithm_config {
        tree_ah_config {
          leaf_node_embedding_count    = 500
          leaf_nodes_to_search_percent = 7
        }
      }
    }
  }
  
  labels = {
    environment = var.environment
    purpose     = "vector-search"
  }
}

# Vertex AI Index Endpoint
resource "google_vertex_ai_index_endpoint" "index_endpoint" {
  display_name = "${var.environment}-index-endpoint"
  region       = var.region
  description  = "Index endpoint for vector search in ${var.environment}"
  
  labels = {
    environment = var.environment
    purpose     = "vector-search"
  }
  
  network = "projects/${var.project_id}/global/networks/${var.vpc_name}"
}

# Vertex AI Workbench Instance (Jupyter notebooks)
resource "google_notebooks_instance" "ml_workbench" {
  name         = "${var.environment}-ml-workbench"
  location     = var.zone
  machine_type = "e2-standard-4"
  
  vm_image {
    project      = "deeplearning-platform-release"
    image_family = "tf-ent-2-11-cu113-notebooks"
  }
  
  instance_owners = [var.service_account_email]
  service_account = var.service_account_email
  
  install_gpu_driver = false
  boot_disk_type     = "PD_SSD"
  boot_disk_size_gb  = 110
  
  no_public_ip    = true
  no_proxy_access = false
  
  network = "projects/${var.project_id}/global/networks/${var.vpc_name}"
  subnet  = "projects/${var.project_id}/regions/${var.region}/subnetworks/${var.subnet_name}"
  
  labels = {
    environment = var.environment
    purpose     = "ml-development"
  }
  
  metadata = {
    terraform = "true"
    proxy-mode = "service_account"
    enable-oslogin = "true"
  }
}

# Custom Training Job Template
resource "google_vertex_ai_custom_job" "training_job_template" {
  display_name = "${var.environment}-training-template"
  region       = var.region
  
  job_spec {
    worker_pool_specs {
      machine_spec {
        machine_type = "n1-standard-4"
      }
      
      replica_count = 1
      
      container_spec {
        image_uri = "gcr.io/cloud-aiplatform/training/tf-cpu.2-8:latest"
        command   = ["python3"]
        args      = ["-m", "trainer.task"]
        
        env {
          name  = "AIP_MODEL_DIR"
          value = "gs://${var.model_bucket_name}/models"
        }
        
        env {
          name  = "AIP_DATA_FORMAT"
          value = "csv"
        }
      }
    }
    
    service_account = var.service_account_email
  }
  
  labels = {
    environment = var.environment
    purpose     = "training-template"
  }
}
