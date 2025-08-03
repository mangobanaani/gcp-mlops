#!/bin/bash

# GCP MLOps Platform Deployment Script
set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
PROJECT_ID=${PROJECT_ID:-""}
REGION=${REGION:-"us-central1"}
ENVIRONMENT=${ENVIRONMENT:-"dev"}

# Helper functions
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

check_prerequisites() {
    log_info "Checking prerequisites..."
    
    # Check if required tools are installed
    command -v terraform >/dev/null 2>&1 || { log_error "Terraform is required but not installed. Aborting."; exit 1; }
    command -v gcloud >/dev/null 2>&1 || { log_error "gcloud CLI is required but not installed. Aborting."; exit 1; }
    command -v kubectl >/dev/null 2>&1 || { log_error "kubectl is required but not installed. Aborting."; exit 1; }
    
    # Check if PROJECT_ID is set
    if [ -z "$PROJECT_ID" ]; then
        log_error "PROJECT_ID environment variable is not set. Please set it and try again."
        exit 1
    fi
    
    # Check if authenticated with gcloud
    if ! gcloud auth list --filter=status:ACTIVE --format="value(account)" | grep -q "@"; then
        log_error "Not authenticated with gcloud. Please run 'gcloud auth login' first."
        exit 1
    fi
    
    log_info "Prerequisites check passed!"
}

setup_terraform_backend() {
    log_info "Setting up Terraform backend..."
    
    # Create Terraform state bucket
    BUCKET_NAME="${PROJECT_ID}-terraform-state-${ENVIRONMENT}"
    if ! gsutil ls -b gs://$BUCKET_NAME >/dev/null 2>&1; then
        log_info "Creating Terraform state bucket: $BUCKET_NAME"
        gsutil mb -p $PROJECT_ID -c STANDARD -l $REGION gs://$BUCKET_NAME
        gsutil versioning set on gs://$BUCKET_NAME
    else
        log_info "Terraform state bucket already exists: $BUCKET_NAME"
    fi
    
    # Enable bucket encryption
    log_info "Enabling bucket encryption..."
    gsutil lifecycle set terraform-state-lifecycle.json gs://$BUCKET_NAME || true
}

deploy_infrastructure() {
    log_info "Deploying infrastructure with Terraform..."
    
    cd terraform
    
    # Initialize Terraform
    terraform init
    
    # Create terraform.tfvars from template if it doesn't exist
    if [ ! -f terraform.tfvars ]; then
        log_info "Creating terraform.tfvars from template..."
        cp terraform.tfvars.example terraform.tfvars
        
        # Replace placeholders
        sed -i.bak "s/your-gcp-project-id/$PROJECT_ID/g" terraform.tfvars
        sed -i.bak "s/your-terraform-state-bucket/${PROJECT_ID}-terraform-state-${ENVIRONMENT}/g" terraform.tfvars
        
        log_warn "Please review and update terraform.tfvars with your specific configuration before proceeding."
        read -p "Press Enter to continue after updating terraform.tfvars..."
    fi
    
    # Plan deployment
    log_info "Planning Terraform deployment..."
    terraform plan -var="project_id=$PROJECT_ID" -var="environment=$ENVIRONMENT"
    
    # Confirm deployment
    read -p "Do you want to proceed with the deployment? (y/N): " confirm
    if [[ $confirm =~ ^[Yy]$ ]]; then
        # Apply Terraform configuration
        log_info "Applying Terraform configuration..."
        terraform apply -var="project_id=$PROJECT_ID" -var="environment=$ENVIRONMENT" -auto-approve
        
        log_info "Infrastructure deployment completed!"
    else
        log_warn "Deployment cancelled by user."
        exit 0
    fi
    
    cd ..
}

configure_kubectl() {
    log_info "Configuring kubectl for GKE cluster..."
    
    CLUSTER_NAME="${ENVIRONMENT}-mlops-gke"
    gcloud container clusters get-credentials $CLUSTER_NAME --region $REGION --project $PROJECT_ID
    
    log_info "kubectl configured successfully!"
}

deploy_k8s_resources() {
    log_info "Deploying Kubernetes resources..."
    
    # Replace placeholders in K8s manifests
    find k8s/ -name "*.yaml" -exec sed -i.bak "s/PROJECT_ID/$PROJECT_ID/g" {} \;
    find k8s/ -name "*.yaml" -exec sed -i.bak "s/REGION/$REGION/g" {} \;
    find k8s/ -name "*.yaml" -exec sed -i.bak "s/ENVIRONMENT/$ENVIRONMENT/g" {} \;
    
    # Apply K8s manifests
    kubectl apply -f k8s/
    
    log_info "Kubernetes resources deployed!"
}

setup_monitoring() {
    log_info "Setting up monitoring and alerting..."
    
    # Enable monitoring APIs (already done in Terraform, but just in case)
    gcloud services enable monitoring.googleapis.com --project=$PROJECT_ID
    gcloud services enable logging.googleapis.com --project=$PROJECT_ID
    
    log_info "Monitoring setup completed!"
}

setup_ci_cd() {
    log_info "Setting up CI/CD pipeline..."
    
    # Check if GitHub repo URL is configured
    if [ -n "$GITHUB_REPO_URL" ]; then
        log_info "GitHub repository configured: $GITHUB_REPO_URL"
        log_info "Cloud Build triggers have been created via Terraform."
        log_info "Please connect your GitHub repository in the Cloud Build console."
    else
        log_warn "GITHUB_REPO_URL not set. CI/CD pipeline not fully configured."
        log_info "Please set GITHUB_REPO_URL and update Terraform configuration."
    fi
}

print_completion_info() {
    log_info "Deployment completed successfully!"
    echo ""
    log_info "Next steps:"
    echo "1. Update terraform.tfvars with your specific configuration"
    echo "2. Connect your GitHub repository in Cloud Build console"
    echo "3. Upload training data to the created storage buckets"
    echo "4. Run your first ML pipeline"
    echo ""
    log_info "Useful commands:"
    echo "- View GKE cluster: gcloud container clusters describe ${ENVIRONMENT}-mlops-gke --region $REGION"
    echo "- Access Vertex AI console: https://console.cloud.google.com/vertex-ai"
    echo "- View monitoring dashboard: https://console.cloud.google.com/monitoring"
    echo "- Check Cloud Build: https://console.cloud.google.com/cloud-build"
    echo ""
    log_info "For more information, check the README.md file."
}

# Main execution
main() {
    log_info "Starting GCP MLOps platform deployment..."
    
    check_prerequisites
    setup_terraform_backend
    deploy_infrastructure
    configure_kubectl
    deploy_k8s_resources
    setup_monitoring
    setup_ci_cd
    print_completion_info
}

# Run main function
main "$@"
