"""
ML Training Pipeline using Vertex AI Pipelines
"""

import os
from typing import Dict, Any
from google.cloud import aiplatform
from kfp.v2 import dsl
from kfp.v2.dsl import component, pipeline, Input, Output, Dataset, Model, Metrics


@component(
    base_image="python:3.9",
    packages_to_install=["google-cloud-aiplatform", "pandas", "scikit-learn"]
)
def data_validation_component(
    input_data: Input[Dataset],
    validated_data: Output[Dataset],
    validation_report: Output[Metrics]
) -> Dict[str, Any]:
    """Validate input data quality and schema."""
    import pandas as pd
    import json
    
    # Load data
    df = pd.read_csv(input_data.path)
    
    # Perform validation checks
    validation_results = {
        "total_rows": len(df),
        "missing_values": df.isnull().sum().to_dict(),
        "data_types": df.dtypes.to_dict(),
        "duplicate_rows": df.duplicated().sum()
    }
    
    # Save validated data
    df.to_csv(validated_data.path, index=False)
    
    # Save validation metrics
    with open(validation_report.path, 'w') as f:
        json.dump(validation_results, f)
    
    return validation_results


@component(
    base_image="python:3.9",
    packages_to_install=["google-cloud-aiplatform", "pandas", "scikit-learn"]
)
def feature_engineering_component(
    input_data: Input[Dataset],
    processed_data: Output[Dataset],
    feature_stats: Output[Metrics]
) -> Dict[str, Any]:
    """Perform feature engineering and preprocessing."""
    import pandas as pd
    import json
    from sklearn.preprocessing import StandardScaler, LabelEncoder
    
    # Load data
    df = pd.read_csv(input_data.path)
    
    # Feature engineering logic here
    # (This is a simplified example)
    
    # Handle categorical variables
    le = LabelEncoder()
    categorical_columns = df.select_dtypes(include=['object']).columns
    for col in categorical_columns:
        if col != 'target':  # Assuming 'target' is the label column
            df[col] = le.fit_transform(df[col].astype(str))
    
    # Scale numerical features
    scaler = StandardScaler()
    numerical_columns = df.select_dtypes(include=['float64', 'int64']).columns
    numerical_columns = [col for col in numerical_columns if col != 'target']
    df[numerical_columns] = scaler.fit_transform(df[numerical_columns])
    
    # Calculate feature statistics
    stats = {
        "feature_count": len(df.columns) - 1,  # Excluding target
        "numerical_features": len(numerical_columns),
        "categorical_features": len(categorical_columns),
        "feature_names": list(df.columns)
    }
    
    # Save processed data
    df.to_csv(processed_data.path, index=False)
    
    # Save feature statistics
    with open(feature_stats.path, 'w') as f:
        json.dump(stats, f)
    
    return stats


@component(
    base_image="python:3.9",
    packages_to_install=["google-cloud-aiplatform", "pandas", "scikit-learn", "joblib"]
)
def model_training_component(
    training_data: Input[Dataset],
    model_artifact: Output[Model],
    training_metrics: Output[Metrics]
) -> Dict[str, Any]:
    """Train the ML model."""
    import pandas as pd
    import json
    import joblib
    from sklearn.ensemble import RandomForestClassifier
    from sklearn.model_selection import train_test_split
    from sklearn.metrics import accuracy_score, precision_score, recall_score, f1_score
    
    # Load training data
    df = pd.read_csv(training_data.path)
    
    # Separate features and target
    X = df.drop('target', axis=1)
    y = df['target']
    
    # Split data
    X_train, X_val, y_train, y_val = train_test_split(
        X, y, test_size=0.2, random_state=42
    )
    
    # Train model
    model = RandomForestClassifier(n_estimators=100, random_state=42)
    model.fit(X_train, y_train)
    
    # Make predictions
    y_pred = model.predict(X_val)
    
    # Calculate metrics
    metrics = {
        "accuracy": accuracy_score(y_val, y_pred),
        "precision": precision_score(y_val, y_pred, average='weighted'),
        "recall": recall_score(y_val, y_pred, average='weighted'),
        "f1_score": f1_score(y_val, y_pred, average='weighted'),
        "training_samples": len(X_train),
        "validation_samples": len(X_val)
    }
    
    # Save model
    joblib.dump(model, model_artifact.path)
    
    # Save metrics
    with open(training_metrics.path, 'w') as f:
        json.dump(metrics, f)
    
    return metrics


@component(
    base_image="python:3.9",
    packages_to_install=["google-cloud-aiplatform", "pandas", "scikit-learn", "joblib"]
)
def model_evaluation_component(
    model_artifact: Input[Model],
    test_data: Input[Dataset],
    evaluation_metrics: Output[Metrics]
) -> Dict[str, Any]:
    """Evaluate the trained model."""
    import pandas as pd
    import json
    import joblib
    from sklearn.metrics import accuracy_score, classification_report, confusion_matrix
    
    # Load model and test data
    model = joblib.load(model_artifact.path)
    df = pd.read_csv(test_data.path)
    
    # Separate features and target
    X_test = df.drop('target', axis=1)
    y_test = df['target']
    
    # Make predictions
    y_pred = model.predict(X_test)
    
    # Calculate detailed metrics
    accuracy = accuracy_score(y_test, y_pred)
    report = classification_report(y_test, y_pred, output_dict=True)
    
    evaluation_results = {
        "test_accuracy": accuracy,
        "classification_report": report,
        "test_samples": len(X_test),
        "model_approved": accuracy > 0.8  # Approval threshold
    }
    
    # Save evaluation metrics
    with open(evaluation_metrics.path, 'w') as f:
        json.dump(evaluation_results, f)
    
    return evaluation_results


@pipeline(
    name="ml-training-pipeline",
    description="End-to-end ML training pipeline",
    pipeline_root="gs://PIPELINE_BUCKET/pipeline_artifacts"
)
def ml_training_pipeline(
    input_data_path: str,
    test_data_path: str,
    project_id: str,
    region: str,
    experiment_name: str = "ml-experiment"
):
    """Complete ML training pipeline."""
    
    # Step 1: Data Validation
    data_validation_task = data_validation_component(
        input_data=dsl.get_uri(input_data_path)
    )
    
    # Step 2: Feature Engineering
    feature_engineering_task = feature_engineering_component(
        input_data=data_validation_task.outputs["validated_data"]
    )
    
    # Step 3: Model Training
    training_task = model_training_component(
        training_data=feature_engineering_task.outputs["processed_data"]
    )
    
    # Step 4: Model Evaluation
    evaluation_task = model_evaluation_component(
        model_artifact=training_task.outputs["model_artifact"],
        test_data=dsl.get_uri(test_data_path)
    )


if __name__ == "__main__":
    # Compile the pipeline
    from kfp.v2 import compiler
    
    compiler.Compiler().compile(
        pipeline_func=ml_training_pipeline,
        package_path="ml_training_pipeline.json"
    )
    
    print("Pipeline compiled successfully!")
    
    # Initialize Vertex AI
    aiplatform.init(
        project=os.getenv("PROJECT_ID"),
        location=os.getenv("REGION", "us-central1")
    )
    
    # Submit the pipeline job
    job = aiplatform.PipelineJob(
        display_name="ml-training-pipeline-run",
        template_path="ml_training_pipeline.json",
        parameter_values={
            "input_data_path": f"gs://{os.getenv('DATA_BUCKET')}/training_data.csv",
            "test_data_path": f"gs://{os.getenv('DATA_BUCKET')}/test_data.csv",
            "project_id": os.getenv("PROJECT_ID"),
            "region": os.getenv("REGION", "us-central1"),
            "experiment_name": f"experiment-{os.getenv('BUILD_ID', 'local')}"
        }
    )
    
    job.submit(
        service_account=os.getenv("SERVICE_ACCOUNT_EMAIL"),
        experiment=os.getenv("EXPERIMENT_NAME", "default-experiment")
    )
    
    print(f"Pipeline job submitted: {job.resource_name}")
