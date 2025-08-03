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

variable "organization_id" {
  description = "GCP Organization ID"
  type        = string
  default     = ""
}

variable "gke_cluster_name" {
  description = "Name of the GKE cluster"
  type        = string
  default     = ""
}

variable "enable_org_policies" {
  description = "Whether to enable organization policies"
  type        = bool
  default     = false
}

variable "enable_vpc_sc" {
  description = "Whether to enable VPC Service Controls"
  type        = bool
  default     = false
}
