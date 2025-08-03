# KMS Key Ring
resource "google_kms_key_ring" "ml_keyring" {
  name     = "${var.environment}-ml-keyring"
  location = var.region
}

# KMS Crypto Key for encryption
resource "google_kms_crypto_key" "ml_key" {
  name            = "${var.environment}-ml-key"
  key_ring        = google_kms_key_ring.ml_keyring.id
  rotation_period = "100 days"
  
  version_template {
    algorithm = "GOOGLE_SYMMETRIC_ENCRYPTION"
  }
  
  lifecycle {
    prevent_destroy = true
  }
}

# Secret Manager secrets for sensitive configuration
resource "google_secret_manager_secret" "db_password" {
  secret_id = "${var.environment}-db-password"
  
  labels = {
    environment = var.environment
    purpose     = "database"
  }
  
  replication {
    automatic = true
  }
}

resource "google_secret_manager_secret_version" "db_password_version" {
  secret      = google_secret_manager_secret.db_password.id
  secret_data = random_password.db_password.result
}

resource "random_password" "db_password" {
  length  = 16
  special = true
}

# Secret for API keys
resource "google_secret_manager_secret" "api_keys" {
  secret_id = "${var.environment}-api-keys"
  
  labels = {
    environment = var.environment
    purpose     = "api-access"
  }
  
  replication {
    automatic = true
  }
}

resource "google_secret_manager_secret_version" "api_keys_version" {
  secret = google_secret_manager_secret.api_keys.id
  secret_data = jsonencode({
    external_api_key = random_password.api_key.result
    ml_service_key   = random_password.ml_service_key.result
  })
}

resource "random_password" "api_key" {
  length  = 32
  special = false
}

resource "random_password" "ml_service_key" {
  length  = 32
  special = false
}

# Binary Authorization Policy
resource "google_binary_authorization_policy" "ml_policy" {
  admission_whitelist_patterns {
    name_pattern = "gcr.io/${var.project_id}/*"
  }
  
  admission_whitelist_patterns {
    name_pattern = "${var.region}-docker.pkg.dev/${var.project_id}/*"
  }
  
  default_admission_rule {
    evaluation_mode  = "REQUIRE_ATTESTATION"
    enforcement_mode = "ENFORCED_BLOCK_AND_AUDIT_LOG"
    
    require_attestations_by = [
      google_binary_authorization_attestor.ml_attestor.name
    ]
  }
  
  cluster_admission_rules {
    cluster                 = "projects/${var.project_id}/locations/${var.region}/clusters/${var.gke_cluster_name}"
    evaluation_mode        = "REQUIRE_ATTESTATION"
    enforcement_mode       = "ENFORCED_BLOCK_AND_AUDIT_LOG"
    
    require_attestations_by = [
      google_binary_authorization_attestor.ml_attestor.name
    ]
  }
}

# Binary Authorization Attestor
resource "google_binary_authorization_attestor" "ml_attestor" {
  name = "${var.environment}-ml-attestor"
  description = "Attestor for ML container images in ${var.environment}"
  
  attestation_authority_note {
    note_reference = google_container_analysis_note.ml_note.name
    
    public_keys {
      id = google_kms_crypto_key.attestor_key.id
      pkix_public_key {
        public_key_pem      = tls_private_key.attestor_key.public_key_pem
        signature_algorithm = "RSA_PSS_2048_SHA256"
      }
    }
  }
}

# Container Analysis Note
resource "google_container_analysis_note" "ml_note" {
  name = "${var.environment}-ml-attestor-note"
  
  attestation_authority {
    hint {
      human_readable_name = "ML Attestor Note"
    }
  }
}

# KMS key for attestor
resource "google_kms_crypto_key" "attestor_key" {
  name            = "${var.environment}-attestor-key"
  key_ring        = google_kms_key_ring.ml_keyring.id
  purpose         = "ASYMMETRIC_SIGN"
  rotation_period = "100 days"
  
  version_template {
    algorithm = "RSA_SIGN_PSS_2048_SHA256"
  }
}

# Private key for attestor
resource "tls_private_key" "attestor_key" {
  algorithm = "RSA"
  rsa_bits  = 2048
}

# Security Command Center notification config
resource "google_security_center_notification_config" "ml_security_notifications" {
  config_id   = "${var.environment}-ml-security"
  organization = var.organization_id
  description = "Security notifications for ML workloads in ${var.environment}"
  pubsub_topic = google_pubsub_topic.security_notifications.id
  
  streaming_config {
    filter = "state=\"ACTIVE\" AND resource_name:\"${var.project_id}\""
  }
}

# Pub/Sub topic for security notifications
resource "google_pubsub_topic" "security_notifications" {
  name = "${var.environment}-security-notifications"
  
  labels = {
    environment = var.environment
    purpose     = "security"
  }
}

# Organization Policy Constraints (if organization admin permissions available)
resource "google_org_policy_policy" "require_shielded_vms" {
  count  = var.enable_org_policies ? 1 : 0
  name   = "projects/${var.project_id}/policies/compute.requireShieldedVm"
  parent = "projects/${var.project_id}"
  
  spec {
    rules {
      enforce = "TRUE"
    }
  }
}

resource "google_org_policy_policy" "restrict_vm_external_ips" {
  count  = var.enable_org_policies ? 1 : 0
  name   = "projects/${var.project_id}/policies/compute.vmExternalIpAccess"
  parent = "projects/${var.project_id}"
  
  spec {
    rules {
      deny_all = "TRUE"
    }
  }
}

# VPC Security Controls
resource "google_access_context_manager_access_policy" "ml_access_policy" {
  count  = var.enable_vpc_sc ? 1 : 0
  parent = "organizations/${var.organization_id}"
  title  = "${var.environment} ML Access Policy"
}

resource "google_access_context_manager_service_perimeter" "ml_perimeter" {
  count  = var.enable_vpc_sc ? 1 : 0
  parent = google_access_context_manager_access_policy.ml_access_policy[0].name
  name   = "accessPolicies/${google_access_context_manager_access_policy.ml_access_policy[0].name}/servicePerimeters/${var.environment}MLPerimeter"
  title  = "${var.environment} ML Service Perimeter"
  
  status {
    restricted_services = [
      "aiplatform.googleapis.com",
      "bigquery.googleapis.com",
      "storage.googleapis.com"
    ]
    
    resources = [
      "projects/${var.project_id}"
    ]
  }
}

# Audit logging configuration
resource "google_logging_project_sink" "security_audit_sink" {
  name = "${var.environment}-security-audit-sink"
  destination = "storage.googleapis.com/${google_storage_bucket.audit_logs_bucket.name}"
  
  filter = "protoPayload.serviceName=\"cloudaudit.googleapis.com\" AND protoPayload.methodName:\"google.cloud\""
  
  unique_writer_identity = true
}

# Storage bucket for audit logs
resource "google_storage_bucket" "audit_logs_bucket" {
  name          = "${var.project_id}-${var.environment}-audit-logs-${random_id.audit_bucket_suffix.hex}"
  location      = var.region
  force_destroy = false
  
  uniform_bucket_level_access = true
  public_access_prevention   = "enforced"
  
  versioning {
    enabled = true
  }
  
  lifecycle_rule {
    condition {
      age = 2555 # 7 years for compliance
    }
    action {
      type = "Delete"
    }
  }
  
  encryption {
    default_kms_key_name = google_kms_crypto_key.ml_key.id
  }
  
  labels = {
    environment = var.environment
    purpose     = "audit-logs"
  }
}

resource "random_id" "audit_bucket_suffix" {
  byte_length = 4
}

# IAM binding for audit logs sink
resource "google_storage_bucket_iam_member" "audit_logs_sink_writer" {
  bucket = google_storage_bucket.audit_logs_bucket.name
  role   = "roles/storage.objectCreator"
  member = google_logging_project_sink.security_audit_sink.writer_identity
}
