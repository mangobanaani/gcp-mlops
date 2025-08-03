# GKE Cluster
resource "google_container_cluster" "gke_cluster" {
  name     = "${var.environment}-mlops-gke"
  location = var.region
  
  # We can't create a cluster with no node pool defined, but we want to only use
  # separately managed node pools. So we create the smallest possible default
  # node pool and immediately delete it.
  remove_default_node_pool = true
  initial_node_count       = 1
  
  network    = "projects/${var.project_id}/global/networks/${var.vpc_name}"
  subnetwork = "projects/${var.project_id}/regions/${var.region}/subnetworks/${var.subnet_name}"
  
  # Enable workload identity
  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }
  
  # Enable network policy
  network_policy {
    enabled = true
  }
  
  # Enable private cluster
  private_cluster_config {
    enable_private_nodes    = true
    enable_private_endpoint = false
    master_ipv4_cidr_block  = "172.16.0.0/28"
    
    master_global_access_config {
      enabled = true
    }
  }
  
  # IP allocation for pods and services
  ip_allocation_policy {
    cluster_secondary_range_name  = var.pod_cidr_name
    services_secondary_range_name = var.service_cidr_name
  }
  
  # Enable Kubernetes alpha features for ML workloads
  enable_kubernetes_alpha = false
  
  # Release channel
  release_channel {
    channel = "STABLE"
  }
  
  # Addons
  addons_config {
    http_load_balancing {
      disabled = false
    }
    
    horizontal_pod_autoscaling {
      disabled = false
    }
    
    network_policy_config {
      disabled = false
    }
    
    dns_cache_config {
      enabled = true
    }
  }
  
  # Binary authorization
  binary_authorization {
    evaluation_mode = "PROJECT_SINGLETON_POLICY_ENFORCE"
  }
  
  # Enable shielded nodes
  enable_shielded_nodes = true
  
  # Maintenance policy
  maintenance_policy {
    recurring_window {
      start_time = "2023-01-01T09:00:00Z"
      end_time   = "2023-01-01T17:00:00Z"
      recurrence = "FREQ=WEEKLY;BYDAY=SA,SU"
    }
  }
  
  # Master auth
  master_auth {
    client_certificate_config {
      issue_client_certificate = false
    }
  }
  
  # Logging and monitoring
  logging_service    = "logging.googleapis.com/kubernetes"
  monitoring_service = "monitoring.googleapis.com/kubernetes"
  
  # Resource usage export
  resource_usage_export_config {
    enable_network_egress_metering       = true
    enable_resource_consumption_metering = true
    
    bigquery_destination {
      dataset_id = "gke_usage_${var.environment}"
    }
  }
  
  # Notification config
  notification_config {
    pubsub {
      enabled = true
      topic   = google_pubsub_topic.gke_notifications.id
    }
  }
  
  lifecycle {
    ignore_changes = [
      initial_node_count,
      node_config,
    ]
  }
}

# Primary node pool for general workloads
resource "google_container_node_pool" "primary_nodes" {
  name       = "${var.environment}-primary-pool"
  location   = var.region
  cluster    = google_container_cluster.gke_cluster.name
  node_count = var.node_count
  
  management {
    auto_repair  = true
    auto_upgrade = true
  }
  
  autoscaling {
    min_node_count = 1
    max_node_count = 10
  }
  
  node_config {
    preemptible  = false
    machine_type = var.node_type
    disk_size_gb = var.disk_size
    disk_type    = "pd-ssd"
    
    # Google recommends custom service accounts that have cloud-platform scope and permissions granted via IAM Roles.
    service_account = google_service_account.gke_service_account.email
    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform"
    ]
    
    labels = {
      environment = var.environment
      node_pool   = "primary"
    }
    
    tags = ["gke-node", "${var.environment}-gke-node"]
    
    shielded_instance_config {
      enable_secure_boot          = true
      enable_integrity_monitoring = true
    }
    
    workload_metadata_config {
      mode = "GKE_METADATA"
    }
  }
  
  upgrade_settings {
    max_surge       = 1
    max_unavailable = 0
  }
}

# GPU node pool for ML training workloads
resource "google_container_node_pool" "gpu_nodes" {
  name       = "${var.environment}-gpu-pool"
  location   = var.region
  cluster    = google_container_cluster.gke_cluster.name
  node_count = 0  # Start with 0, scale as needed
  
  management {
    auto_repair  = true
    auto_upgrade = true
  }
  
  autoscaling {
    min_node_count = 0
    max_node_count = 5
  }
  
  node_config {
    preemptible  = true  # Use preemptible for cost savings on training
    machine_type = "n1-standard-4"
    disk_size_gb = 100
    disk_type    = "pd-ssd"
    
    # Add GPU
    guest_accelerator {
      type  = "nvidia-tesla-t4"
      count = 1
    }
    
    service_account = google_service_account.gke_service_account.email
    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform"
    ]
    
    labels = {
      environment = var.environment
      node_pool   = "gpu"
      workload    = "ml-training"
    }
    
    tags = ["gke-node", "${var.environment}-gke-node", "gpu-node"]
    
    taint {
      key    = "nvidia.com/gpu"
      value  = "true"
      effect = "NO_SCHEDULE"
    }
    
    shielded_instance_config {
      enable_secure_boot          = true
      enable_integrity_monitoring = true
    }
    
    workload_metadata_config {
      mode = "GKE_METADATA"
    }
  }
  
  upgrade_settings {
    max_surge       = 1
    max_unavailable = 0
  }
}

# Service account for GKE nodes
resource "google_service_account" "gke_service_account" {
  account_id   = "${var.environment}-gke-node-sa"
  display_name = "GKE Node Service Account - ${var.environment}"
  description  = "Service account for GKE nodes in ${var.environment}"
}

# IAM bindings for GKE service account
resource "google_project_iam_member" "gke_node_permissions" {
  for_each = toset([
    "roles/logging.logWriter",
    "roles/monitoring.metricWriter",
    "roles/monitoring.viewer",
    "roles/storage.objectViewer",
    "roles/artifactregistry.reader"
  ])
  
  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.gke_service_account.email}"
}

# Pub/Sub topic for GKE notifications
resource "google_pubsub_topic" "gke_notifications" {
  name = "${var.environment}-gke-notifications"
  
  labels = {
    environment = var.environment
    purpose     = "gke-notifications"
  }
}
