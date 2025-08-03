# Notification channels
resource "google_monitoring_notification_channel" "email" {
  count        = length(var.notification_emails)
  display_name = "Email ${var.notification_emails[count.index]}"
  type         = "email"
  
  labels = {
    email_address = var.notification_emails[count.index]
  }
  
  enabled = true
}

resource "google_monitoring_notification_channel" "slack" {
  count        = var.slack_webhook_url != "" ? 1 : 0
  display_name = "Slack Channel"
  type         = "slack"
  
  labels = {
    channel_name = var.slack_channel_name
    url          = var.slack_webhook_url
  }
  
  enabled = true
}

# Alert policy for model accuracy degradation
resource "google_monitoring_alert_policy" "model_accuracy_alert" {
  count               = var.enable_monitoring ? 1 : 0
  display_name        = "${var.environment} - Model Accuracy Degradation"
  combiner            = "OR"
  enabled             = true
  notification_channels = concat(
    google_monitoring_notification_channel.email[*].name,
    google_monitoring_notification_channel.slack[*].name
  )
  
  conditions {
    display_name = "Model accuracy below threshold"
    
    condition_threshold {
      filter          = "resource.type=\"gce_instance\""
      duration        = "300s"
      comparison      = "COMPARISON_LESS_THAN"
      threshold_value = var.accuracy_threshold
      
      aggregations {
        alignment_period   = "300s"
        per_series_aligner = "ALIGN_MEAN"
      }
    }
  }
  
  alert_strategy {
    auto_close = "1800s"
  }
  
  documentation {
    content = "Model accuracy has dropped below the acceptable threshold of ${var.accuracy_threshold}. Please investigate the model performance and consider retraining."
  }
}

# Alert policy for data drift detection
resource "google_monitoring_alert_policy" "data_drift_alert" {
  count               = var.enable_monitoring ? 1 : 0
  display_name        = "${var.environment} - Data Drift Detected"
  combiner            = "OR"
  enabled             = true
  notification_channels = concat(
    google_monitoring_notification_channel.email[*].name,
    google_monitoring_notification_channel.slack[*].name
  )
  
  conditions {
    display_name = "Data drift threshold exceeded"
    
    condition_threshold {
      filter          = "resource.type=\"bigquery_dataset\""
      duration        = "600s"
      comparison      = "COMPARISON_GREATER_THAN"
      threshold_value = var.drift_threshold
      
      aggregations {
        alignment_period   = "600s"
        per_series_aligner = "ALIGN_MEAN"
      }
    }
  }
  
  documentation {
    content = "Data drift has been detected in the input features. The distribution has changed significantly from the training data."
  }
}

# Alert policy for prediction latency
resource "google_monitoring_alert_policy" "prediction_latency_alert" {
  count               = var.enable_monitoring ? 1 : 0
  display_name        = "${var.environment} - High Prediction Latency"
  combiner            = "OR"
  enabled             = true
  notification_channels = concat(
    google_monitoring_notification_channel.email[*].name,
    google_monitoring_notification_channel.slack[*].name
  )
  
  conditions {
    display_name = "Prediction latency above threshold"
    
    condition_threshold {
      filter          = "resource.type=\"aiplatform.googleapis.com/Endpoint\""
      duration        = "300s"
      comparison      = "COMPARISON_GREATER_THAN"
      threshold_value = var.latency_threshold_ms
      
      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_MEAN"
      }
    }
  }
  
  documentation {
    content = "Model prediction latency has exceeded ${var.latency_threshold_ms}ms. This may indicate performance issues with the serving infrastructure."
  }
}

# Alert policy for pipeline failures
resource "google_monitoring_alert_policy" "pipeline_failure_alert" {
  count               = var.enable_monitoring ? 1 : 0
  display_name        = "${var.environment} - Pipeline Failure"
  combiner            = "OR"
  enabled             = true
  notification_channels = concat(
    google_monitoring_notification_channel.email[*].name,
    google_monitoring_notification_channel.slack[*].name
  )
  
  conditions {
    display_name = "Pipeline job failed"
    
    condition_threshold {
      filter          = "resource.type=\"aiplatform.googleapis.com/PipelineJob\""
      duration        = "60s"
      comparison      = "COMPARISON_GREATER_THAN"
      threshold_value = 0
      
      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_RATE"
      }
    }
  }
  
  documentation {
    content = "A ML pipeline job has failed. Please check the Vertex AI console for error details and logs."
  }
}

# Custom dashboard for ML monitoring
resource "google_monitoring_dashboard" "ml_dashboard" {
  count           = var.enable_monitoring ? 1 : 0
  dashboard_json = jsonencode({
    displayName = "${var.environment} MLOps Dashboard"
    mosaicLayout = {
      tiles = [
        {
          width = 6
          height = 4
          widget = {
            title = "Model Accuracy Over Time"
            xyChart = {
              dataSets = [{
                timeSeriesQuery = {
                  timeSeriesFilter = {
                    filter = "resource.type=\"gce_instance\""
                  }
                }
              }]
            }
          }
        },
        {
          width = 6
          height = 4
          widget = {
            title = "Prediction Volume"
            xyChart = {
              dataSets = [{
                timeSeriesQuery = {
                  timeSeriesFilter = {
                    filter = "resource.type=\"aiplatform.googleapis.com/Endpoint\""
                  }
                }
              }]
            }
          }
        },
        {
          width = 6
          height = 4
          widget = {
            title = "Model Latency"
            xyChart = {
              dataSets = [{
                timeSeriesQuery = {
                  timeSeriesFilter = {
                    filter = "resource.type=\"aiplatform.googleapis.com/Endpoint\""
                  }
                }
              }]
            }
          }
        },
        {
          width = 6
          height = 4
          widget = {
            title = "Pipeline Success Rate"
            xyChart = {
              dataSets = [{
                timeSeriesQuery = {
                  timeSeriesFilter = {
                    filter = "resource.type=\"aiplatform.googleapis.com/PipelineJob\""
                  }
                }
              }]
            }
          }
        }
      ]
    }
  })
}

# Log-based metrics for custom monitoring
resource "google_logging_metric" "model_prediction_errors" {
  count  = var.enable_logging ? 1 : 0
  name   = "${var.environment}_model_prediction_errors"
  filter = "resource.type=\"aiplatform.googleapis.com/Endpoint\" AND severity=\"ERROR\""
  
  metric_descriptor {
    metric_kind = "GAUGE"
    value_type  = "INT64"
    unit        = "1"
    display_name = "Model Prediction Errors"
  }
  
  value_extractor = "EXTRACT(jsonPayload.error_count)"
  
  label_extractors = {
    model_name = "EXTRACT(jsonPayload.model_name)"
    endpoint_id = "EXTRACT(resource.labels.endpoint_id)"
  }
}

resource "google_logging_metric" "data_quality_issues" {
  count  = var.enable_logging ? 1 : 0
  name   = "${var.environment}_data_quality_issues"
  filter = "resource.type=\"bigquery_dataset\" AND jsonPayload.data_quality_check=\"FAILED\""
  
  metric_descriptor {
    metric_kind = "GAUGE"
    value_type  = "INT64"
    unit        = "1"
    display_name = "Data Quality Issues"
  }
  
  value_extractor = "EXTRACT(jsonPayload.issue_count)"
  
  label_extractors = {
    dataset_id = "EXTRACT(resource.labels.dataset_id)"
    table_id   = "EXTRACT(jsonPayload.table_id)"
  }
}

# SLO for model availability
resource "google_monitoring_slo" "model_availability_slo" {
  count        = var.enable_monitoring ? 1 : 0
  service      = google_monitoring_service.ml_service[0].service_id
  slo_id       = "${var.environment}-model-availability"
  display_name = "Model Availability SLO"
  
  goal                = 0.99
  rolling_period_days = 30
  
  basic_sli {
    availability {
      enabled = true
    }
  }
}

# Service for SLO monitoring
resource "google_monitoring_service" "ml_service" {
  count        = var.enable_monitoring ? 1 : 0
  service_id   = "${var.environment}-ml-service"
  display_name = "ML Service - ${var.environment}"
  
  basic_service {
    service_type = "APP_ENGINE"
    service_labels = {
      module_id = "ml-serving"
    }
  }
}
