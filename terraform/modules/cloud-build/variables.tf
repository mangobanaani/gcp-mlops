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

variable "github_repo_url" {
  description = "GitHub repository URL for CI/CD"
  type        = string
  default     = ""
}

variable "build_trigger_name" {
  description = "Name for Cloud Build trigger"
  type        = string
  default     = "mlops-pipeline-trigger"
}

variable "service_account_email" {
  description = "Email of the service account for Cloud Build"
  type        = string
}

variable "trigger_branch" {
  description = "Git branch to trigger builds"
  type        = string
  default     = "main"
}

variable "enable_training_trigger" {
  description = "Whether to enable the training trigger"
  type        = bool
  default     = true
}

variable "enable_deployment_trigger" {
  description = "Whether to enable the deployment trigger"
  type        = bool
  default     = true
}

variable "enable_private_pool" {
  description = "Whether to create a private worker pool"
  type        = bool
  default     = false
}

variable "vpc_name" {
  description = "Name of the VPC for private worker pool"
  type        = string
  default     = ""
}

variable "model_bucket_name" {
  description = "Name of the model storage bucket"
  type        = string
  default     = ""
}
