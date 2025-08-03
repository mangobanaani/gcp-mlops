output "metadata_store" {
  description = "Vertex AI metadata store"
  value       = google_vertex_ai_metadata_store.metadata_store.name
}

output "metadata_store_id" {
  description = "ID of the Vertex AI metadata store"
  value       = google_vertex_ai_metadata_store.metadata_store.id
}

output "tensorboard_instance" {
  description = "Vertex AI Tensorboard instance"
  value       = google_vertex_ai_tensorboard.tensorboard.name
}

output "tensorboard_web_app_uri" {
  description = "Web app URI for Tensorboard"
  value       = google_vertex_ai_tensorboard.tensorboard.web_app_uri
}

output "featurestore_name" {
  description = "Name of the Vertex AI Feature Store"
  value       = google_vertex_ai_featurestore.featurestore.name
}

output "featurestore_id" {
  description = "ID of the Vertex AI Feature Store"
  value       = google_vertex_ai_featurestore.featurestore.id
}

output "vector_index_name" {
  description = "Name of the vector index"
  value       = google_vertex_ai_index.vector_index.name
}

output "index_endpoint_name" {
  description = "Name of the index endpoint"
  value       = google_vertex_ai_index_endpoint.index_endpoint.name
}

output "workbench_instance_name" {
  description = "Name of the Workbench instance"
  value       = google_notebooks_instance.ml_workbench.name
}

output "workbench_proxy_uri" {
  description = "Proxy URI for accessing the Workbench instance"
  value       = google_notebooks_instance.ml_workbench.proxy_uri
}

output "training_job_template_name" {
  description = "Name of the training job template"
  value       = google_vertex_ai_custom_job.training_job_template.name
}

# Entity types
output "users_entity_type_id" {
  description = "ID of the users entity type"
  value       = google_vertex_ai_featurestore_entitytype.users.id
}

output "items_entity_type_id" {
  description = "ID of the items entity type"
  value       = google_vertex_ai_featurestore_entitytype.items.id
}
