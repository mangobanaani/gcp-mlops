"""
Model monitoring and drift detection module
"""

import os
import json
import logging
from typing import Dict, Any, List
from datetime import datetime, timedelta

import pandas as pd
import numpy as np
from google.cloud import aiplatform, bigquery, monitoring_v3, storage
from evidently import ColumnMapping
from evidently.report import Report
from evidently.metric_preset import DataDriftPreset, DataQualityPreset

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)


class ModelMonitor:
    """Model monitoring and drift detection class."""
    
    def __init__(self, project_id: str, region: str, environment: str):
        self.project_id = project_id
        self.region = region
        self.environment = environment
        
        # Initialize clients
        self.bq_client = bigquery.Client(project=project_id)
        self.storage_client = storage.Client(project=project_id)
        self.monitoring_client = monitoring_v3.MetricServiceClient()
        
        # Initialize Vertex AI
        aiplatform.init(project=project_id, location=region)
    
    def detect_data_drift(self, reference_data: pd.DataFrame, 
                         current_data: pd.DataFrame,
                         target_column: str = None) -> Dict[str, Any]:
        """Detect data drift between reference and current data."""
        
        logger.info("Starting data drift detection...")
        
        # Configure column mapping
        column_mapping = ColumnMapping()
        if target_column:
            column_mapping.target = target_column
        
        # Create drift report
        drift_report = Report(metrics=[
            DataDriftPreset(),
            DataQualityPreset()
        ])
        
        # Run the report
        drift_report.run(
            reference_data=reference_data,
            current_data=current_data,
            column_mapping=column_mapping
        )
        
        # Extract results
        report_dict = drift_report.as_dict()
        
        # Calculate drift score
        drift_score = self._calculate_drift_score(report_dict)
        
        results = {
            "drift_detected": drift_score > 0.1,  # Threshold
            "drift_score": drift_score,
            "timestamp": datetime.now().isoformat(),
            "reference_data_size": len(reference_data),
            "current_data_size": len(current_data),
            "detailed_report": report_dict
        }
        
        logger.info(f"Drift detection completed. Drift score: {drift_score}")
        return results
    
    def _calculate_drift_score(self, report_dict: Dict) -> float:
        """Calculate overall drift score from report."""
        
        drift_metrics = report_dict.get("metrics", [])
        drift_scores = []
        
        for metric in drift_metrics:
            if "result" in metric and "drift_score" in metric["result"]:
                drift_scores.append(metric["result"]["drift_score"])
        
        return np.mean(drift_scores) if drift_scores else 0.0
    
    def monitor_model_performance(self, model_name: str, 
                                endpoint_id: str = None) -> Dict[str, Any]:
        """Monitor model performance metrics."""
        
        logger.info(f"Monitoring performance for model: {model_name}")
        
        # Query prediction data from BigQuery
        query = f"""
        SELECT 
            prediction,
            confidence,
            timestamp,
            model_name,
            model_version
        FROM `{self.project_id}.{self.environment}_model_monitoring.predictions`
        WHERE model_name = '{model_name}'
        AND timestamp >= TIMESTAMP_SUB(CURRENT_TIMESTAMP(), INTERVAL 24 HOUR)
        ORDER BY timestamp DESC
        """
        
        try:
            df = self.bq_client.query(query).to_dataframe()
            
            if df.empty:
                logger.warning(f"No prediction data found for model: {model_name}")
                return {"error": "No prediction data found"}
            
            # Calculate performance metrics
            metrics = {
                "total_predictions": len(df),
                "avg_confidence": df["confidence"].mean(),
                "min_confidence": df["confidence"].min(),
                "max_confidence": df["confidence"].max(),
                "low_confidence_predictions": len(df[df["confidence"] < 0.7]),
                "prediction_volume_trend": self._calculate_volume_trend(df),
                "latest_model_version": df["model_version"].iloc[0] if not df.empty else None
            }
            
            logger.info(f"Performance monitoring completed for {model_name}")
            return metrics
            
        except Exception as e:
            logger.error(f"Error monitoring model performance: {str(e)}")
            return {"error": str(e)}
    
    def _calculate_volume_trend(self, df: pd.DataFrame) -> str:
        """Calculate prediction volume trend."""
        
        df["hour"] = pd.to_datetime(df["timestamp"]).dt.floor("H")
        hourly_counts = df.groupby("hour").size()
        
        if len(hourly_counts) < 2:
            return "insufficient_data"
        
        # Simple trend calculation
        recent_avg = hourly_counts.tail(6).mean()  # Last 6 hours
        previous_avg = hourly_counts.head(-6).mean()  # Previous hours
        
        if recent_avg > previous_avg * 1.2:
            return "increasing"
        elif recent_avg < previous_avg * 0.8:
            return "decreasing"
        else:
            return "stable"
    
    def check_data_quality(self, dataset_id: str, table_id: str) -> Dict[str, Any]:
        """Check data quality for a specific table."""
        
        logger.info(f"Checking data quality for {dataset_id}.{table_id}")
        
        query = f"""
        SELECT 
            COUNT(*) as total_rows,
            COUNT(DISTINCT id) as unique_ids,
            COUNTIF(target IS NULL) as null_targets,
            AVG(target) as avg_target,
            STDDEV(target) as stddev_target,
            MIN(timestamp) as earliest_record,
            MAX(timestamp) as latest_record
        FROM `{self.project_id}.{dataset_id}.{table_id}`
        WHERE DATE(timestamp) = CURRENT_DATE()
        """
        
        try:
            results = self.bq_client.query(query).to_dataframe()
            
            if results.empty:
                return {"error": "No data found for today"}
            
            row = results.iloc[0]
            quality_metrics = {
                "total_rows": int(row["total_rows"]),
                "unique_ids": int(row["unique_ids"]),
                "duplicate_rate": 1 - (row["unique_ids"] / row["total_rows"]),
                "null_target_rate": row["null_targets"] / row["total_rows"],
                "avg_target": float(row["avg_target"]) if pd.notna(row["avg_target"]) else None,
                "stddev_target": float(row["stddev_target"]) if pd.notna(row["stddev_target"]) else None,
                "data_freshness_hours": self._calculate_data_freshness(row["latest_record"]),
                "quality_score": self._calculate_quality_score(row)
            }
            
            logger.info("Data quality check completed")
            return quality_metrics
            
        except Exception as e:
            logger.error(f"Error checking data quality: {str(e)}")
            return {"error": str(e)}
    
    def _calculate_data_freshness(self, latest_timestamp) -> float:
        """Calculate data freshness in hours."""
        if pd.isna(latest_timestamp):
            return None
        
        now = datetime.now(latest_timestamp.tzinfo)
        return (now - latest_timestamp).total_seconds() / 3600
    
    def _calculate_quality_score(self, row) -> float:
        """Calculate overall data quality score (0-1)."""
        
        scores = []
        
        # Completeness score (non-null targets)
        if row["total_rows"] > 0:
            completeness = 1 - (row["null_targets"] / row["total_rows"])
            scores.append(completeness)
        
        # Uniqueness score (no duplicates)
        if row["total_rows"] > 0:
            uniqueness = row["unique_ids"] / row["total_rows"]
            scores.append(uniqueness)
        
        # Data volume score (sufficient data)
        volume_score = min(row["total_rows"] / 1000, 1.0)  # Normalize to 1000 rows
        scores.append(volume_score)
        
        return np.mean(scores) if scores else 0.0
    
    def send_alert(self, alert_type: str, message: str, severity: str = "WARNING"):
        """Send monitoring alert."""
        
        logger.info(f"Sending {severity} alert: {alert_type}")
        
        # Create custom metric for alerting
        metric_name = f"custom.googleapis.com/ml_monitoring/{alert_type.lower()}"
        
        # Here you would integrate with your alerting system
        # For now, we'll log the alert
        alert_data = {
            "alert_type": alert_type,
            "message": message,
            "severity": severity,
            "timestamp": datetime.now().isoformat(),
            "environment": self.environment,
            "project_id": self.project_id
        }
        
        logger.warning(f"ALERT: {json.dumps(alert_data, indent=2)}")
        
        return alert_data


def main():
    """Main monitoring function."""
    
    # Get configuration from environment variables
    project_id = os.getenv("PROJECT_ID")
    region = os.getenv("REGION", "us-central1")
    environment = os.getenv("ENVIRONMENT", "dev")
    
    if not project_id:
        logger.error("PROJECT_ID environment variable not set")
        return
    
    # Initialize monitor
    monitor = ModelMonitor(project_id, region, environment)
    
    # Run monitoring checks
    logger.info("Starting ML monitoring checks...")
    
    # Check data quality
    data_quality = monitor.check_data_quality(
        f"{environment}_ml_data", 
        "training_data"
    )
    
    if "error" not in data_quality:
        if data_quality.get("quality_score", 0) < 0.8:
            monitor.send_alert(
                "DATA_QUALITY_DEGRADATION",
                f"Data quality score dropped to {data_quality['quality_score']:.2f}",
                "WARNING"
            )
    
    # Monitor model performance (example)
    model_performance = monitor.monitor_model_performance("default-model")
    
    if "error" not in model_performance:
        if model_performance.get("avg_confidence", 1.0) < 0.7:
            monitor.send_alert(
                "LOW_MODEL_CONFIDENCE",
                f"Average model confidence dropped to {model_performance['avg_confidence']:.2f}",
                "CRITICAL"
            )
    
    logger.info("Monitoring checks completed")


if __name__ == "__main__":
    main()
