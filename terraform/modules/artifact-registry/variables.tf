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

variable "enable_maven_repo" {
  description = "Whether to create a Maven repository"
  type        = bool
  default     = false
}

variable "docker_readers" {
  description = "List of members who can read from the Docker repository"
  type        = list(string)
  default     = []
}

variable "docker_writers" {
  description = "List of members who can write to the Docker repository"
  type        = list(string)
  default     = []
}

variable "python_readers" {
  description = "List of members who can read from the Python repository"
  type        = list(string)
  default     = []
}

variable "python_writers" {
  description = "List of members who can write to the Python repository"
  type        = list(string)
  default     = []
}
