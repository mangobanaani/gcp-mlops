output "kms_key_id" {
  description = "ID of the KMS encryption key"
  value       = google_kms_crypto_key.ml_key.id
}

output "kms_keyring_id" {
  description = "ID of the KMS key ring"
  value       = google_kms_key_ring.ml_keyring.id
}

output "db_password_secret_id" {
  description = "ID of the database password secret"
  value       = google_secret_manager_secret.db_password.secret_id
}

output "api_keys_secret_id" {
  description = "ID of the API keys secret"
  value       = google_secret_manager_secret.api_keys.secret_id
}

output "binary_authorization_policy_id" {
  description = "ID of the Binary Authorization policy"
  value       = google_binary_authorization_policy.ml_policy.id
}

output "attestor_name" {
  description = "Name of the Binary Authorization attestor"
  value       = google_binary_authorization_attestor.ml_attestor.name
}

output "security_notifications_topic" {
  description = "Pub/Sub topic for security notifications"
  value       = google_pubsub_topic.security_notifications.name
}

output "audit_logs_bucket_name" {
  description = "Name of the audit logs storage bucket"
  value       = google_storage_bucket.audit_logs_bucket.name
}

output "audit_sink_writer_identity" {
  description = "Writer identity of the audit log sink"
  value       = google_logging_project_sink.security_audit_sink.writer_identity
}

output "access_policy_name" {
  description = "Name of the VPC Service Controls access policy"
  value       = var.enable_vpc_sc ? google_access_context_manager_access_policy.ml_access_policy[0].name : ""
}

output "service_perimeter_name" {
  description = "Name of the VPC Service Controls service perimeter"
  value       = var.enable_vpc_sc ? google_access_context_manager_service_perimeter.ml_perimeter[0].name : ""
}
