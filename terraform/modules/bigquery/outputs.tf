output "ml_dataset_id" {
  description = "ID of the ML dataset"
  value       = google_bigquery_dataset.ml_dataset.dataset_id
}

output "ml_dataset_location" {
  description = "Location of the ML dataset"
  value       = google_bigquery_dataset.ml_dataset.location
}

output "feature_store_dataset_id" {
  description = "ID of the feature store dataset"
  value       = google_bigquery_dataset.feature_store_dataset.dataset_id
}

output "model_monitoring_dataset_id" {
  description = "ID of the model monitoring dataset"
  value       = google_bigquery_dataset.model_monitoring_dataset.dataset_id
}

output "experiments_dataset_id" {
  description = "ID of the experiments dataset"
  value       = google_bigquery_dataset.experiments_dataset.dataset_id
}

output "training_data_table_id" {
  description = "ID of the training data table"
  value       = google_bigquery_table.training_data.table_id
}

output "predictions_table_id" {
  description = "ID of the predictions table"
  value       = google_bigquery_table.model_predictions.table_id
}

output "experiment_results_table_id" {
  description = "ID of the experiment results table"
  value       = google_bigquery_table.experiment_results.table_id
}

output "data_quality_transfer_config_id" {
  description = "ID of the data quality transfer config"
  value       = google_bigquery_data_transfer_config.data_quality_check.id
}
