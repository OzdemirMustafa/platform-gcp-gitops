# External Secrets Operator (ESO) Configuration

This directory contains all configurations for managing secrets using External Secrets Operator with GCP Secret Manager.

## 📁 Directory Structure

```
eso/
├── operator/                    # ESO installation manifests
│   ├── namespace.yaml          # External Secrets namespace
│   └── install.yaml            # ArgoCD Application for ESO
├── secretstores/               # SecretStore configurations
│   ├── gcp-secret-manager-test.yaml
│   ├── gcp-secret-manager-preprod.yaml
│   └── gcp-secret-manager-prod.yaml
├── externalsecrets/            # ExternalSecret resources
│   ├── test/                  # Test environment secrets
│   ├── preprod/                # PreProd environment secrets
│   └── prod/                  # Production environment secrets
├── setup-gcp-secrets.sh        # Script to create secrets in GCP
└── README.md                   # This documentation
```

## 🚀 Installation Steps

### 1. Prerequisites

- GKE cluster running
- `gcloud` CLI configured
- `kubectl` access to cluster
- ArgoCD installed
- GCP project with Secret Manager API enabled

### 2. Enable GCP Secret Manager API

```bash
gcloud services enable secretmanager.googleapis.com --project=YOUR-PROJECT-ID
```

### 3. Create GCP Service Account

```bash
# Create service account
gcloud iam service-accounts create external-secrets-sa \
    --display-name="External Secrets Operator SA" \
    --project=YOUR-PROJECT-ID

# Grant Secret Manager permissions
gcloud projects add-iam-policy-binding YOUR-PROJECT-ID \
    --member="serviceAccount:external-secrets-sa@YOUR-PROJECT-ID.iam.gserviceaccount.com" \
    --role="roles/secretmanager.secretAccessor"

# Enable Workload Identity binding
gcloud iam service-accounts add-iam-policy-binding \
    external-secrets-sa@YOUR-PROJECT-ID.iam.gserviceaccount.com \
    --role roles/iam.workloadIdentityUser \
    --member "serviceAccount:YOUR-PROJECT-ID.svc.id.goog[external-secrets/external-secrets-sa]"
```

### 4. Create Secrets in GCP Secret Manager

```bash
# Make the script executable
chmod +x setup-gcp-secrets.sh

# Set your project ID
export GCP_PROJECT_ID="YOUR-PROJECT-ID"

# Run the script to create all secrets
./setup-gcp-secrets.sh
```

### 5. Update Configuration Files

Replace placeholder values in the following files:

#### secretstores/*.yaml
- Replace `YOUR-GCP-PROJECT-ID` with your actual GCP project ID
- Replace cluster location and names with your actual values

#### Example:
```yaml
projectID: "my-project-123"
clusterLocation: us-central1
clusterName: my-gke-cluster
```

### 6. Deploy External Secrets Operator

```bash
# Option 1: Using kubectl
kubectl apply -f operator/namespace.yaml
kubectl apply -f operator/install.yaml

# Option 2: Using ArgoCD (recommended)
kubectl apply -f operator/install.yaml  # This creates ArgoCD Application
```

### 7. Deploy SecretStores

```bash
# Deploy all SecretStores
kubectl apply -f secretstores/

# Or deploy individually per environment
kubectl apply -f secretstores/gcp-secret-manager-test.yaml
kubectl apply -f secretstores/gcp-secret-manager-preprod.yaml
kubectl apply -f secretstores/gcp-secret-manager-prod.yaml
```

### 8. Deploy ExternalSecrets

```bash
# Deploy for specific environment
kubectl apply -f externalsecrets/test/
kubectl apply -f externalsecrets/preprod/
kubectl apply -f externalsecrets/prod/
```

## 🔐 Secret Management

### Secret Naming Convention

Secrets in GCP Secret Manager follow this pattern:
```
{component}-{environment}-{secret-name}
```

Examples:
- `argocd-test-admin-password`
- `grafana-prod-db-password`
- `alertmanager-preprod-slack-api-url`

### Updating Secrets

To update an existing secret in GCP:

```bash
# Update secret value
echo -n 'new-secret-value' | gcloud secrets versions add SECRET_NAME --data-file=-

# Example: Update ArgoCD admin password for production
echo -n 'NewSecurePassword123!' | gcloud secrets versions add argocd-prod-admin-password --data-file=-
```

### Verifying Secret Sync

```bash
# Check ExternalSecret status
kubectl get externalsecrets -A

# Check if secrets are created
kubectl get secrets -n argocd
kubectl get secrets -n cattle-system
kubectl get secrets -n cattle-monitoring-system

# Describe ExternalSecret for details
kubectl describe externalsecret argocd-admin-password -n argocd
```

## 🔍 Troubleshooting

### Common Issues

#### 1. ExternalSecret not syncing
```bash
# Check ESO operator logs
kubectl logs -n external-secrets deployment/external-secrets -f

# Check ExternalSecret status
kubectl get externalsecret -n argocd argocd-admin-password -o yaml
```

#### 2. Permission denied errors
```bash
# Verify service account permissions
gcloud projects get-iam-policy YOUR-PROJECT-ID \
    --flatten="bindings[].members" \
    --filter="bindings.members:external-secrets-sa@YOUR-PROJECT-ID.iam.gserviceaccount.com"

# Verify workload identity binding
kubectl describe sa external-secrets-sa -n external-secrets
```

#### 3. Secret not found in GCP
```bash
# List all secrets
gcloud secrets list --project=YOUR-PROJECT-ID

# Check specific secret
gcloud secrets describe SECRET_NAME --project=YOUR-PROJECT-ID
```

## 🏷️ Secret Requirements by Component

### ArgoCD
- `admin-password`: Admin user password
- `server.secretkey`: Server encryption key
- `oidc.google.clientId`: Google OAuth client ID (prod only)
- `oidc.google.clientSecret`: Google OAuth secret (prod only)
- `github.token`: GitHub access token

### Rancher
- `bootstrapPassword`: Initial admin password
- `s3.accessKey`: Backup storage access key
- `s3.secretKey`: Backup storage secret key

### Grafana
- `admin-password`: Admin password
- `secret-key`: Session encryption key
- `database.*`: PostgreSQL credentials (prod only)
- `google.clientId`: OAuth client ID (prod only)
- `google.clientSecret`: OAuth secret (prod only)

### AlertManager
- `slack-api-url`: Slack webhook URL
- `pagerduty-service-key`: PagerDuty integration key (prod only)

## 🔄 Migration from Hardcoded Secrets

If migrating from hardcoded secrets:

1. Create secrets in GCP Secret Manager using the setup script
2. Deploy ESO and SecretStores
3. Deploy ExternalSecrets to create Kubernetes secrets
4. Update Helm values to reference the new secret names
5. Remove hardcoded values from Git

## 📚 References

- [External Secrets Operator Documentation](https://external-secrets.io/)
- [GCP Secret Manager](https://cloud.google.com/secret-manager/docs)
- [Workload Identity](https://cloud.google.com/kubernetes-engine/docs/how-to/workload-identity)

## 🆘 Support

For issues or questions:
1. Check the troubleshooting section above
2. Review ESO operator logs
3. Verify GCP permissions and secret existence
4. Contact the platform team at #platform-support