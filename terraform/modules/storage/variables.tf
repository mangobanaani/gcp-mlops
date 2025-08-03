variable "project_id" {
  description = "The GCP project ID"
  type        = string
}

variable "region" {
  description = "The GCP region"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "storage_location" {
  description = "Location for Cloud Storage buckets"
  type        = string
  default     = "US"
}

variable "vertex_ai_service_account_email" {
  description = "Email of the Vertex AI service account"
  type        = string
  default     = ""
}

variable "create_terraform_state_bucket" {
  description = "Whether to create a Terraform state bucket"
  type        = bool
  default     = false
}
