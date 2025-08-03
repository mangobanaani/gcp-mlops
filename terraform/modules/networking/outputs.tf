output "vpc_name" {
  description = "Name of the VPC"
  value       = google_compute_network.vpc.name
}

output "vpc_self_link" {
  description = "Self link of the VPC"
  value       = google_compute_network.vpc.self_link
}

output "subnet_name" {
  description = "Name of the subnet"
  value       = google_compute_subnetwork.subnet.name
}

output "subnet_self_link" {
  description = "Self link of the subnet"
  value       = google_compute_subnetwork.subnet.self_link
}

output "pod_cidr_name" {
  description = "Name of the pod CIDR range"
  value       = "${var.environment}-pods"
}

output "service_cidr_name" {
  description = "Name of the service CIDR range"
  value       = "${var.environment}-services"
}

output "router_name" {
  description = "Name of the Cloud Router"
  value       = google_compute_router.router.name
}

output "nat_name" {
  description = "Name of the NAT Gateway"
  value       = google_compute_router_nat.nat.name
}
