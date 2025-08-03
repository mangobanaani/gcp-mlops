variable "project_id" {
  description = "The GCP project ID"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "bq_dataset_location" {
  description = "Location for BigQuery datasets"
  type        = string
  default     = "US"
}

variable "vertex_ai_service_account_email" {
  description = "Email of the Vertex AI service account"
  type        = string
  default     = ""
}

variable "kms_key_name" {
  description = "KMS key name for encryption"
  type        = string
  default     = ""
}
