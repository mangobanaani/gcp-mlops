# Development Environment Setup

## Prerequisites

1. **Google Cloud SDK**
   ```bash
   # Install gcloud CLI
   curl https://sdk.cloud.google.com | bash
   exec -l $SHELL
   gcloud init
   ```

2. **Terraform**
   ```bash
   # macOS
   brew install terraform
   
   # Linux
   wget https://releases.hashicorp.com/terraform/1.5.0/terraform_1.5.0_linux_amd64.zip
   unzip terraform_1.5.0_linux_amd64.zip
   sudo mv terraform /usr/local/bin/
   ```

3. **kubectl**
   ```bash
   # Install kubectl
   gcloud components install kubectl
   ```

4. **Docker**
   ```bash
   # Follow Docker installation guide for your OS
   # https://docs.docker.com/get-docker/
   ```

## Project Setup

1. **Clone the repository**
   ```bash
   git clone <your-repo-url>
   cd gcp_mlops
   ```

2. **Set up environment variables**
   ```bash
   export PROJECT_ID="your-gcp-project-id"
   export REGION="us-central1"
   export ENVIRONMENT="dev"
   export GITHUB_REPO_URL="https://github.com/your-username/gcp-mlops"
   ```

3. **Authenticate with GCP**
   ```bash
   gcloud auth login
   gcloud config set project $PROJECT_ID
   gcloud auth application-default login
   ```

4. **Enable required APIs**
   ```bash
   gcloud services enable \
     compute.googleapis.com \
     container.googleapis.com \
     cloudbuild.googleapis.com \
     aiplatform.googleapis.com \
     bigquery.googleapis.com \
     storage.googleapis.com \
     monitoring.googleapis.com \
     logging.googleapis.com \
     artifactregistry.googleapis.com \
     secretmanager.googleapis.com \
     cloudkms.googleapis.com
   ```

## Quick Deployment

Run the automated deployment script:

```bash
./deploy.sh
```

## Manual Deployment Steps

### 1. Infrastructure Deployment

```bash
cd terraform

# Copy and update configuration
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values

# Initialize and deploy
terraform init
terraform plan
terraform apply
```

### 2. Configure kubectl

```bash
gcloud container clusters get-credentials dev-mlops-gke \
  --region us-central1 --project $PROJECT_ID
```

### 3. Deploy Kubernetes Resources

```bash
# Update placeholder values in K8s manifests
find k8s/ -name "*.yaml" -exec sed -i "s/PROJECT_ID/$PROJECT_ID/g" {} \;

# Apply manifests
kubectl apply -f k8s/
```

### 4. Build and Push Initial Container

```bash
# Build Docker image
docker build -t $REGION-docker.pkg.dev/$PROJECT_ID/dev-docker/ml-pipeline:latest .

# Configure Docker authentication
gcloud auth configure-docker $REGION-docker.pkg.dev

# Push image
docker push $REGION-docker.pkg.dev/$PROJECT_ID/dev-docker/ml-pipeline:latest
```

## Accessing Services

### Vertex AI Console
```
https://console.cloud.google.com/vertex-ai?project=$PROJECT_ID
```

### GKE Cluster
```bash
kubectl get nodes
kubectl get pods -A
```

### Cloud Build
```
https://console.cloud.google.com/cloud-build?project=$PROJECT_ID
```

### Monitoring Dashboard
```
https://console.cloud.google.com/monitoring?project=$PROJECT_ID
```

## Running ML Pipelines

### 1. Upload Sample Data

```bash
# Create sample training data
gsutil cp sample_data/training_data.csv gs://$PROJECT_ID-dev-mlops-data-*/
gsutil cp sample_data/test_data.csv gs://$PROJECT_ID-dev-mlops-data-*/
```

### 2. Run Training Pipeline

```bash
cd ml-pipelines
python training_pipeline.py
```

### 3. Monitor Pipeline

Check the Vertex AI Pipelines console for execution status and logs.

## Development Workflow

### 1. Make Changes

Edit your ML code, pipelines, or infrastructure configurations.

### 2. Test Locally

```bash
# Run tests
pytest tests/

# Lint code
black .
flake8 .
```

### 3. Build and Test Container

```bash
docker build -t ml-pipeline:test .
docker run --rm ml-pipeline:test python -m pytest tests/
```

### 4. Deploy Changes

```bash
# Commit and push changes (triggers CI/CD)
git add .
git commit -m "Update ML pipeline"
git push origin main

# Or deploy manually
terraform apply
```

## Troubleshooting

### Common Issues

1. **Permission Errors**
   ```bash
   # Check IAM permissions
   gcloud projects get-iam-policy $PROJECT_ID
   
   # Add required roles
   gcloud projects add-iam-policy-binding $PROJECT_ID \
     --member="user:your-email@domain.com" \
     --role="roles/owner"
   ```

2. **API Not Enabled**
   ```bash
   # Check enabled APIs
   gcloud services list --enabled
   
   # Enable missing APIs
   gcloud services enable <api-name>
   ```

3. **Terraform State Issues**
   ```bash
   # Import existing resources
   terraform import google_project_service.compute compute.googleapis.com
   
   # Reset state (use carefully)
   terraform state rm <resource>
   ```

4. **Container Build Failures**
   ```bash
   # Check Cloud Build logs
   gcloud builds list
   gcloud builds log <build-id>
   
   # Test locally
   docker build --no-cache .
   ```

### Useful Commands

```bash
# View Terraform outputs
terraform output

# Check GKE cluster status
gcloud container clusters describe dev-mlops-gke --region us-central1

# View Cloud Storage buckets
gsutil ls

# Check BigQuery datasets
bq ls

# View Vertex AI models
gcloud ai models list --region=us-central1

# Check monitoring metrics
gcloud logging read "resource.type=gke_container" --limit=10
```

## Security Best Practices

1. **Use service accounts with minimal permissions**
2. **Enable audit logging**
3. **Encrypt data at rest and in transit**
4. **Use VPC Service Controls for sensitive workloads**
5. **Regularly rotate secrets and keys**
6. **Monitor for security threats**

## Cost Optimization

1. **Use preemptible instances for training**
2. **Set up budget alerts**
3. **Use lifecycle policies for storage**
4. **Monitor resource usage**
5. **Scale down non-production environments**

## Support

For issues and questions:
1. Check the troubleshooting section above
2. Review Google Cloud documentation
3. Check GitHub issues
4. Contact your platform team
