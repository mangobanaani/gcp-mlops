# GCP MLOps Platform with Terraform

A small MLOps platform on Google Cloud Platform (GCP) using Terraform for infrastructure as code.

## Architecture Overview

This platform provides end-to-end machine learning operations infrastructure with the following capabilities:

- **Infrastructure as Code**: Terraform for all GCP resources
- **ML Pipeline Orchestration**: Vertex AI Pipelines
- **Model Registry**: Vertex AI Model Registry
- **Monitoring & Observability**: Cloud Monitoring, Cloud Logging
- **CI/CD Pipelines**: Cloud Build with automated testing and deployment
- **Data Management**: BigQuery, Cloud Storage
- **Model Serving**: Vertex AI Endpoints
- **Feature Store**: Vertex AI Feature Store
- **Experiment Tracking**: Vertex AI Experiments

## System Architecture

```mermaid
graph TB
    subgraph "Development & CI/CD"
        GH[GitHub Repository]
        CB[Cloud Build]
        AR[Artifact Registry]
    end
    
    subgraph "GCP MLOps Platform"
        subgraph "Networking"
            VPC[VPC Network]
            NAT[Cloud NAT]
        end
        
        subgraph "Compute & Orchestration"
            GKE[GKE Cluster]
            VAP[Vertex AI Pipelines]
        end
        
        subgraph "ML Platform"
            VAT[Vertex AI Training]
            VAM[Vertex AI Models]
            VAE[Vertex AI Endpoints]
            VFS[Vertex AI Feature Store]
            TB[Tensorboard]
        end
        
        subgraph "Data & Storage"
            BQ[BigQuery]
            GCS[Cloud Storage]
        end
        
        subgraph "Security & Monitoring"
            KMS[Cloud KMS]
            MON[Cloud Monitoring]
            LOG[Cloud Logging]
            IAM[Identity & Access Management]
        end
    end
    
    GH --> CB
    CB --> AR
    CB --> GKE
    CB --> VAP
    
    VAP --> VAT
    VAT --> VAM
    VAM --> VAE
    
    GKE --> VFS
    VAT --> BQ
    VAT --> GCS
    VAE --> MON
    
    VPC --> GKE
    VPC --> NAT
    KMS --> BQ
    KMS --> GCS
    IAM --> VAT
    IAM --> VAE
```

## ML Pipeline Flow

```mermaid
graph LR
    subgraph "Data Ingestion"
        RD[Raw Data]
        DV[Data Validation]
    end
    
    subgraph "Feature Engineering"
        FE[Feature Engineering]
        FS[Feature Store]
    end
    
    subgraph "Model Development"
        MT[Model Training]
        ME[Model Evaluation]
        MR[Model Registry]
    end
    
    subgraph "Model Deployment"
        MD[Model Deployment]
        EP[Vertex AI Endpoint]
        MON[Model Monitoring]
    end
    
    RD --> DV
    DV --> FE
    FE --> FS
    FS --> MT
    MT --> ME
    ME --> MR
    MR --> MD
    MD --> EP
    EP --> MON
    MON --> DV
```

## Infrastructure Components

```mermaid
graph TB
    subgraph "Terraform Modules"
        NET[Networking Module]
        IAM[IAM Module]
        GKE[GKE Module]
        VAI[Vertex AI Module]
        BQ[BigQuery Module]
        STG[Storage Module]
        AR[Artifact Registry Module]
        CB[Cloud Build Module]
        MON[Monitoring Module]
        SEC[Security Module]
    end
    
    subgraph "GCP Resources"
        VPC[VPC Networks]
        SA[Service Accounts]
        K8S[Kubernetes Cluster]
        ML[ML Platform]
        DW[Data Warehouse]
        OBJ[Object Storage]
        REG[Container Registry]
        CICD[CI/CD Pipeline]
        ALERT[Alerting]
        ENCRYPT[Encryption]
    end
    
    NET --> VPC
    IAM --> SA
    GKE --> K8S
    VAI --> ML
    BQ --> DW
    STG --> OBJ
    AR --> REG
    CB --> CICD
    MON --> ALERT
    SEC --> ENCRYPT
```

## Project Structure

```
gcp_mlops/
├── terraform/                 # Infrastructure as Code
│   ├── main.tf               # Main Terraform configuration
│   ├── variables.tf          # Variable definitions
│   ├── outputs.tf           # Output definitions
│   └── modules/             # Reusable Terraform modules
│       ├── networking/      # VPC, subnets, firewall rules
│       ├── iam/            # Service accounts and roles
│       ├── gke/           # Kubernetes cluster
│       ├── vertex-ai/     # ML platform components
│       ├── bigquery/      # Data warehouse
│       ├── storage/       # Cloud Storage buckets
│       ├── artifact-registry/ # Container repositories
│       ├── cloud-build/   # CI/CD pipelines
│       ├── monitoring/    # Alerts and dashboards
│       └── security/      # KMS, secrets, policies
├── ml-pipelines/            # ML Pipeline definitions
│   └── training_pipeline.py # Vertex AI pipeline example
├── models/                  # Model training code
│   └── trainer.py          # Training script example
├── cicd/                   # CI/CD pipeline configurations
│   ├── cloudbuild.yaml    # Cloud Build configuration
│   └── vertex-ai-config.yaml # Vertex AI job config
├── k8s/                    # Kubernetes manifests
│   └── pipeline-config.yaml # K8s resources for ML
├── monitoring/             # Monitoring and alerting scripts
│   └── drift_detection.py # Data drift monitoring
├── docs/                   # Documentation
│   ├── ARCHITECTURE.md    # Detailed architecture
│   └── SETUP.md          # Setup instructions
├── deploy.sh              # Automated deployment script
├── requirements.txt       # Python dependencies
├── Dockerfile            # Container definition
├── terraform.tfvars.example # Configuration template
└── README.md             # This file
```

## Quick Start

### Prerequisites
- GCP Project with billing enabled
- Terraform >= 1.5.0
- gcloud CLI configured and authenticated
- Docker installed
- kubectl installed

### Automated Deployment

```bash
# Set environment variables
export PROJECT_ID="your-gcp-project-id"
export REGION="us-central1"
export ENVIRONMENT="dev"

# Clone and navigate to project
git clone <repository-url>
cd gcp_mlops

# Run automated deployment
./deploy.sh
```

### Manual Deployment

```bash
# Configure Terraform
cd terraform
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your specific values

# Initialize and deploy infrastructure
terraform init
terraform plan -var="project_id=$PROJECT_ID"
terraform apply -var="project_id=$PROJECT_ID"

# Configure kubectl for GKE
gcloud container clusters get-credentials dev-mlops-gke \
  --region $REGION --project $PROJECT_ID

# Deploy Kubernetes resources
kubectl apply -f k8s/
```

### Verify Deployment

```bash
# Check Terraform outputs
terraform output

# Verify GKE cluster
kubectl get nodes

# Check Vertex AI resources
gcloud ai models list --region=$REGION

# View monitoring dashboard
echo "Monitoring: https://console.cloud.google.com/monitoring?project=$PROJECT_ID"
```

## Platform Features

### Infrastructure Components
- **Compute**: Google Kubernetes Engine (GKE) cluster with auto-scaling
- **Storage**: Cloud Storage buckets with lifecycle policies
- **Database**: BigQuery data warehouse with ML-optimized schemas
- **ML Platform**: Vertex AI for complete ML lifecycle management
- **Networking**: VPC with private subnets and security controls
- **Security**: IAM with least privilege and KMS encryption

### Machine Learning Capabilities
- **Pipeline Orchestration**: Kubeflow Pipelines on Vertex AI
- **Model Training**: Distributed training with GPU support
- **Model Registry**: Versioned model artifacts with lineage tracking
- **Feature Store**: Centralized feature management and serving
- **Model Serving**: Auto-scaling endpoints with A/B testing
- **Experiment Tracking**: MLflow integration with Vertex AI Experiments

### CI/CD Pipeline
- **Source Control**: GitHub integration with webhook triggers
- **Build**: Cloud Build for container image creation
- **Test**: Automated testing for models and infrastructure
- **Deploy**: Multi-environment deployment with approval workflows
- **Monitoring**: Pipeline health and performance tracking

### Security & Compliance
- **Authentication**: Workload Identity for secure service access
- **Authorization**: Role-based access control (RBAC)
- **Encryption**: Data encryption at rest and in transit
- **Audit**: Cloud Audit Logs for compliance requirements
- **Network Security**: Private clusters and VPC Service Controls
- **Secret Management**: Google Secret Manager integration

### Monitoring & Observability
- **Infrastructure Monitoring**: GKE, Vertex AI, and BigQuery metrics
- **Model Monitoring**: Performance drift and data quality checks
- **Alerting**: Custom alerts for ML-specific metrics
- **Logging**: Centralized logging with structured format
- **Dashboards**: Pre-built monitoring dashboards
- **SLI/SLO**: Service level monitoring for production models

## Environment Management

The platform supports multiple isolated environments:

- **Development**: For experimentation and development work
- **Staging**: For testing and validation before production
- **Production**: For live model serving and business operations

Each environment maintains complete isolation with:
- Separate GCP projects or resource namespacing
- Independent CI/CD pipelines and approval workflows
- Isolated data storage and processing
- Environment-specific access controls and security policies
- Dedicated monitoring and alerting configurations

## Configuration

### Terraform Variables

Key configuration options in `terraform.tfvars`:

```hcl
# Project Configuration
project_id = "your-gcp-project-id"
region = "us-central1"
environment = "dev"

# Networking
vpc_cidr = "10.0.0.0/16"
subnet_cidr = "10.0.1.0/24"

# GKE Configuration
gke_node_count = 3
gke_node_type = "e2-standard-4"

# CI/CD Integration
github_repo_url = "https://github.com/your-username/gcp-mlops"
```

### Environment Variables

Required environment variables for deployment:

```bash
export PROJECT_ID="your-gcp-project-id"
export REGION="us-central1"
export ENVIRONMENT="dev"
export GITHUB_REPO_URL="https://github.com/your-username/gcp-mlops"
```

## Cost Optimization

The platform includes several cost optimization features:

- **Preemptible Instances**: GPU nodes use preemptible instances for training
- **Auto-scaling**: GKE cluster scales down during low usage
- **Lifecycle Policies**: Automatic data archiving and deletion
- **Resource Monitoring**: Alerts for unexpected cost increases
- **Right-sizing**: Recommendations for optimal resource allocation

## Troubleshooting

### Common Issues

1. **Terraform State Conflicts**
   ```bash
   terraform force-unlock <lock-id>
   ```

2. **GKE Connection Issues**
   ```bash
   gcloud container clusters get-credentials <cluster-name> --region <region>
   ```

3. **Permission Errors**
   ```bash
   gcloud auth application-default login
   gcloud projects add-iam-policy-binding <project-id> \
     --member="user:your-email@domain.com" \
     --role="roles/owner"
   ```

### Useful Commands

```bash
# View all resources
terraform state list

# Check cluster status
kubectl get nodes
kubectl get pods -A

# View logs
kubectl logs -f <pod-name>
gcloud logging read "resource.type=gke_container" --limit=10

# Monitor pipelines
gcloud ai custom-jobs list --region=us-central1
```

## Documentation

- [Setup Guide](docs/SETUP.md) - Detailed setup instructions
- [Architecture Guide](docs/ARCHITECTURE.md) - Comprehensive architecture documentation
- [Platform Summary](PLATFORM_SUMMARY.md) - Complete feature overview

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

Please follow the existing code style and include appropriate documentation.

## Support

For questions and issues:
- Review the documentation in the `docs/` directory
- Check existing GitHub issues
- Consult Google Cloud documentation
- Contact your platform team

## License

This project is licensed under the GNU General Public License v3.0 - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- Google Cloud Platform ML platform
- Terraform for infrastructure as code capabilities
- Kubeflow community for pipeline orchestration
- Open source ML tools and libraries
