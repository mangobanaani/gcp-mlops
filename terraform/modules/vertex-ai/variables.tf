variable "project_id" {
  description = "The GCP project ID"
  type        = string
}

variable "region" {
  description = "The GCP region for Vertex AI resources"
  type        = string
}

variable "zone" {
  description = "The GCP zone"
  type        = string
  default     = ""
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "service_account_email" {
  description = "Email of the service account for Vertex AI"
  type        = string
}

variable "model_bucket_name" {
  description = "Name of the model storage bucket"
  type        = string
  default     = ""
}

variable "vpc_name" {
  description = "Name of the VPC"
  type        = string
  default     = ""
}

variable "subnet_name" {
  description = "Name of the subnet"
  type        = string
  default     = ""
}

variable "kms_key_name" {
  description = "KMS key name for encryption"
  type        = string
  default     = ""
}
