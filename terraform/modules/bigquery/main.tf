# ML Dataset for training data
resource "google_bigquery_dataset" "ml_dataset" {
  dataset_id  = "${var.environment}_ml_data"
  location    = var.bq_dataset_location
  description = "Dataset for ML training data in ${var.environment}"
  
  labels = {
    environment = var.environment
    purpose     = "ml-training"
    managed_by  = "terraform"
  }
  
  # Access controls
  access {
    role          = "OWNER"
    user_by_email = data.google_client_config.current.email
  }
  
  access {
    role                = "READER"
    service_account_id  = var.vertex_ai_service_account_email
  }
  
  access {
    role                = "WRITER"
    service_account_id  = var.vertex_ai_service_account_email
  }
  
  # Default table expiration (30 days)
  default_table_expiration_ms = 2592000000
  
  # Encryption
  default_encryption_configuration {
    kms_key_name = var.kms_key_name
  }
}

# Feature Store Dataset
resource "google_bigquery_dataset" "feature_store_dataset" {
  dataset_id  = "${var.environment}_feature_store"
  location    = var.bq_dataset_location
  description = "Dataset for feature store data in ${var.environment}"
  
  labels = {
    environment = var.environment
    purpose     = "feature-store"
    managed_by  = "terraform"
  }
  
  access {
    role          = "OWNER"
    user_by_email = data.google_client_config.current.email
  }
  
  access {
    role                = "READER"
    service_account_id  = var.vertex_ai_service_account_email
  }
  
  access {
    role                = "WRITER"
    service_account_id  = var.vertex_ai_service_account_email
  }
  
  default_encryption_configuration {
    kms_key_name = var.kms_key_name
  }
}

# Model Monitoring Dataset
resource "google_bigquery_dataset" "model_monitoring_dataset" {
  dataset_id  = "${var.environment}_model_monitoring"
  location    = var.bq_dataset_location
  description = "Dataset for model monitoring and drift detection in ${var.environment}"
  
  labels = {
    environment = var.environment
    purpose     = "model-monitoring"
    managed_by  = "terraform"
  }
  
  access {
    role          = "OWNER"
    user_by_email = data.google_client_config.current.email
  }
  
  access {
    role                = "READER"
    service_account_id  = var.vertex_ai_service_account_email
  }
  
  access {
    role                = "WRITER"
    service_account_id  = var.vertex_ai_service_account_email
  }
  
  default_encryption_configuration {
    kms_key_name = var.kms_key_name
  }
}

# Experiment Tracking Dataset
resource "google_bigquery_dataset" "experiments_dataset" {
  dataset_id  = "${var.environment}_experiments"
  location    = var.bq_dataset_location
  description = "Dataset for ML experiment tracking in ${var.environment}"
  
  labels = {
    environment = var.environment
    purpose     = "experiment-tracking"
    managed_by  = "terraform"
  }
  
  access {
    role          = "OWNER"
    user_by_email = data.google_client_config.current.email
  }
  
  access {
    role                = "READER"
    service_account_id  = var.vertex_ai_service_account_email
  }
  
  access {
    role                = "WRITER"
    service_account_id  = var.vertex_ai_service_account_email
  }
  
  default_encryption_configuration {
    kms_key_name = var.kms_key_name
  }
}

# Example table for training data
resource "google_bigquery_table" "training_data" {
  dataset_id = google_bigquery_dataset.ml_dataset.dataset_id
  table_id   = "training_data"
  
  description = "Training data table"
  
  labels = {
    environment = var.environment
    purpose     = "training"
  }
  
  schema = jsonencode([
    {
      name = "id"
      type = "STRING"
      mode = "REQUIRED"
      description = "Unique identifier"
    },
    {
      name = "features"
      type = "JSON"
      mode = "NULLABLE"
      description = "Feature vector"
    },
    {
      name = "target"
      type = "FLOAT"
      mode = "NULLABLE"
      description = "Target variable"
    },
    {
      name = "timestamp"
      type = "TIMESTAMP"
      mode = "REQUIRED"
      description = "Data timestamp"
    }
  ])
  
  time_partitioning {
    type  = "DAY"
    field = "timestamp"
  }
  
  clustering = ["id"]
}

# Table for model predictions
resource "google_bigquery_table" "model_predictions" {
  dataset_id = google_bigquery_dataset.model_monitoring_dataset.dataset_id
  table_id   = "predictions"
  
  description = "Model predictions for monitoring"
  
  labels = {
    environment = var.environment
    purpose     = "predictions"
  }
  
  schema = jsonencode([
    {
      name = "prediction_id"
      type = "STRING"
      mode = "REQUIRED"
      description = "Unique prediction identifier"
    },
    {
      name = "model_name"
      type = "STRING"
      mode = "REQUIRED"
      description = "Name of the model"
    },
    {
      name = "model_version"
      type = "STRING"
      mode = "REQUIRED"
      description = "Version of the model"
    },
    {
      name = "input_features"
      type = "JSON"
      mode = "NULLABLE"
      description = "Input features"
    },
    {
      name = "prediction"
      type = "JSON"
      mode = "NULLABLE"
      description = "Model prediction"
    },
    {
      name = "confidence"
      type = "FLOAT"
      mode = "NULLABLE"
      description = "Prediction confidence score"
    },
    {
      name = "timestamp"
      type = "TIMESTAMP"
      mode = "REQUIRED"
      description = "Prediction timestamp"
    }
  ])
  
  time_partitioning {
    type  = "DAY"
    field = "timestamp"
  }
  
  clustering = ["model_name", "model_version"]
}

# Table for experiment results
resource "google_bigquery_table" "experiment_results" {
  dataset_id = google_bigquery_dataset.experiments_dataset.dataset_id
  table_id   = "experiment_results"
  
  description = "ML experiment results and metrics"
  
  labels = {
    environment = var.environment
    purpose     = "experiments"
  }
  
  schema = jsonencode([
    {
      name = "experiment_id"
      type = "STRING"
      mode = "REQUIRED"
      description = "Unique experiment identifier"
    },
    {
      name = "experiment_name"
      type = "STRING"
      mode = "REQUIRED"
      description = "Name of the experiment"
    },
    {
      name = "run_id"
      type = "STRING"
      mode = "REQUIRED"
      description = "Unique run identifier"
    },
    {
      name = "parameters"
      type = "JSON"
      mode = "NULLABLE"
      description = "Experiment parameters"
    },
    {
      name = "metrics"
      type = "JSON"
      mode = "NULLABLE"
      description = "Experiment metrics"
    },
    {
      name = "artifacts_uri"
      type = "STRING"
      mode = "NULLABLE"
      description = "URI to experiment artifacts"
    },
    {
      name = "status"
      type = "STRING"
      mode = "REQUIRED"
      description = "Experiment status"
    },
    {
      name = "created_at"
      type = "TIMESTAMP"
      mode = "REQUIRED"
      description = "Creation timestamp"
    },
    {
      name = "completed_at"
      type = "TIMESTAMP"
      mode = "NULLABLE"
      description = "Completion timestamp"
    }
  ])
  
  time_partitioning {
    type  = "DAY"
    field = "created_at"
  }
  
  clustering = ["experiment_name", "status"]
}

# Data source for current client config
data "google_client_config" "current" {}

# Scheduled query for data quality monitoring
resource "google_bigquery_data_transfer_config" "data_quality_check" {
  display_name   = "${var.environment}-data-quality-check"
  location       = var.bq_dataset_location
  data_source_id = "scheduled_query"
  
  schedule                = "every day 02:00"
  destination_dataset_id  = google_bigquery_dataset.model_monitoring_dataset.dataset_id
  
  params = {
    destination_table_name_template = "data_quality_results_{run_date}"
    write_disposition               = "WRITE_TRUNCATE"
    query = <<EOF
WITH data_quality_metrics AS (
  SELECT
    CURRENT_DATE() as check_date,
    COUNT(*) as total_records,
    COUNT(DISTINCT id) as unique_ids,
    COUNT(*) - COUNT(DISTINCT id) as duplicate_records,
    COUNTIF(target IS NULL) as null_targets,
    AVG(target) as avg_target,
    STDDEV(target) as stddev_target
  FROM `${var.project_id}.${google_bigquery_dataset.ml_dataset.dataset_id}.training_data`
  WHERE DATE(timestamp) = CURRENT_DATE() - 1
)
SELECT * FROM data_quality_metrics
EOF
  }
}
