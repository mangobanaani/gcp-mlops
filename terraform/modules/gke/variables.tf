variable "project_id" {
  description = "The GCP project ID"
  type        = string
}

variable "region" {
  description = "The GCP region"
  type        = string
}

variable "zone" {
  description = "The GCP zone"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "vpc_name" {
  description = "Name of the VPC"
  type        = string
}

variable "subnet_name" {
  description = "Name of the subnet"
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

variable "pod_cidr_name" {
  description = "Name of the pod CIDR range"
  type        = string
  default     = ""
}

variable "service_cidr_name" {
  description = "Name of the service CIDR range"
  type        = string
  default     = ""
}

variable "node_count" {
  description = "Number of nodes in the GKE cluster"
  type        = number
  default     = 3
}

variable "node_type" {
  description = "Machine type for GKE nodes"
  type        = string
  default     = "e2-standard-4"
}

variable "disk_size" {
  description = "Disk size for GKE nodes in GB"
  type        = number
  default     = 100
}
