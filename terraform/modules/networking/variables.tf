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

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
}

variable "subnet_cidr" {
  description = "CIDR block for subnet"
  type        = string
}

variable "pod_cidr" {
  description = "CIDR block for GKE pods"
  type        = string
}

variable "service_cidr" {
  description = "CIDR block for GKE services"
  type        = string
}
