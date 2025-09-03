# Platform GCP GitOps Repository

This repository contains all the configurations required for managing Kubernetes clusters running on Google Cloud Platform (GCP) using the GitOps approach.

## 📋 Table of Contents

- [Overview](#overview)
- [Directory Structure](#directory-structure)
- [Environments](#environments)
- [Components](#components)
- [Installation](#installation)
- [Security](#security)
- [Monitoring and Alerting](#monitoring-and-alerting)
- [Screenshots](#screenshots)

## 🎯 Overview

This GitOps repository provides automatic deployment of Kubernetes platform components for three different environments (Test, PreProd, Prod). All configurations are managed by ArgoCD and consistency is ensured through continuous synchronization.

### Key Features
- **GitOps-Based Management**: All changes are managed through Git
- **Multi-Environment Support**: Test, PreProd, and Production environments
- **Secure Secret Management**: External Secrets Operator integration
- **Full Stack Monitoring**: Prometheus, Grafana, AlertManager
- **Automatic Synchronization**: Continuous deployment with ArgoCD

## 📁 Directory Structure

```
platform-gcp-gitops/
│
├── README.md                           # Main documentation (this file)
│
├── bootstrap/                          # Platform bootstrap configurations
│   ├── README.md                       # Bootstrap documentation
│   ├── secrets-template.yaml           # Secret templates
│   │
│   ├── test/                           # Test environment configurations
│   │   ├── 00-namespace/               # Namespace definitions
│   │   │   └── namespaces.yaml
│   │   ├── 01-argocd/                  # ArgoCD configuration
│   │   │   └── argocd.yaml
│   │   ├── 02-rancher/                 # Rancher configuration  
│   │   │   └── rancher.yaml
│   │   └── 03-cattle-monitoring-system/ # Monitoring stack
│   │       ├── cattle-monitoring.yaml
│   │       └── cattle-monitoring-crd.yaml
│   │
│   ├── preprod/                        # PreProd environment (same structure as Test)
│   │   ├── 00-namespace/
│   │   ├── 01-argocd/
│   │   ├── 02-rancher/
│   │   └── 03-cattle-monitoring-system/
│   │
│   └── prod/                           # Production environment (same structure as Test)
│       ├── 00-namespace/
│       ├── 01-argocd/
│       ├── 02-rancher/
│       └── 03-cattle-monitoring-system/
│
└── component-screenshots/              # Platform component images
    ├── argocddashboard.png
    ├── rancherdashboard.png
    ├── rancherlogin.png
    ├── cpualert.png
    ├── memoryalert.png
    ├── diskalert.png
    └── slackgetalerted.png
```

## 🌍 Environments

### Test Environment
- **Purpose**: Development and testing use
- **Features**: 
  - Minimal resource usage
  - Single replica deployments
  - Basic monitoring
  - HTTP access (for development)
- **Resource Limits**: Low CPU/Memory

### PreProd Environment
- **Purpose**: Pre-production validation and testing
- **Features**:
  - Medium resource usage
  - 2-3 replica deployments
  - High Availability (HA) configuration
  - SSL/TLS mandatory
  - Backup configuration
- **Resource Limits**: Medium CPU/Memory

### Production Environment
- **Purpose**: Live production environment
- **Features**:
  - High resource usage
  - 3+ replica deployments
  - Full High Availability
  - Auto-scaling enabled
  - OAuth/OIDC integration
  - PagerDuty alerting
  - 30-day retention
- **Resource Limits**: High CPU/Memory

## 🔧 Components

### 1. ArgoCD
**GitOps Continuous Delivery Tool**
- Automatic application synchronization
- Git-based deployment
- RBAC and OAuth integration
- Multi-cluster management

**Environment Configurations:**
- Test: 1 replica, basic auth
- PreProd: 2 replicas, RBAC enabled
- Prod: 3 replicas, OIDC/OAuth, auto-scaling

### 2. Rancher
**Kubernetes Management Platform**
- Multi-cluster management
- User and access management
- Cluster monitoring
- Backup and restore

**Environment Configurations:**
- Test: Port-forward access, HA disabled
- PreProd: Ingress access, HA enabled, backup
- Prod: Full HA, audit log, automated backup

### 3. Cattle Monitoring System
**Prometheus Stack (Prometheus + Grafana + AlertManager)**
- Metrics collection and storage
- Dashboard and visualization
- Alert management
- Slack/PagerDuty integration

**Environment Configurations:**
- Test: 7-day retention, basic alerting
- PreProd: 15-day retention, Slack alerting
- Prod: 30-day retention, PagerDuty + Slack, PostgreSQL backend

### 4. External Secrets
**Secure Secret Management**
- GCP Secret Manager integration
- Automatic secret rotation
- Encrypted storage

## 🚀 Installation

### Prerequisites
- GKE Cluster (1.27+)
- kubectl CLI
- gcloud CLI
- Helm 3.x
- Git

### 1. Cluster Preparation
```bash
# Connect to GKE cluster
gcloud container clusters get-credentials CLUSTER_NAME --region=REGION --project=PROJECT_ID

# Create namespaces
kubectl apply -f bootstrap/[ENVIRONMENT]/00-namespace/
```

### 2. External Secrets Installation
```bash
# Install External Secrets Operator
helm repo add external-secrets https://charts.external-secrets.io
helm install external-secrets external-secrets/external-secrets -n external-secrets --create-namespace

# Configure GCP Secret Manager
kubectl apply -f bootstrap/secrets-template.yaml
```

### 3. ArgoCD Installation
```bash
# Create ArgoCD namespace and CRDs
kubectl create namespace argocd
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

# Deploy bootstrap application
kubectl apply -f bootstrap/[ENVIRONMENT]/01-argocd/
```

### 4. Platform Components Deployment
```bash
# Deploy Rancher
kubectl apply -f bootstrap/[ENVIRONMENT]/02-rancher/

# Deploy monitoring stack
kubectl apply -f bootstrap/[ENVIRONMENT]/03-cattle-monitoring-system/
```

### 5. Initial Access
```bash
# Get ArgoCD admin password
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d

# Port forwarding (for test environment)
kubectl port-forward svc/argocd-server -n argocd 8080:443
```

## 🔐 Security

### Secret Management
All sensitive data is managed through **External Secrets Operator**:

#### Secret Path Format
```yaml
# Test environment
<path:secret/data/component-test#key>

# PreProd environment  
<path:secret/data/component-preprod#key>

# Production environment
<path:secret/data/component-prod#key>
```

### Security Measures
✅ **No Hardcoded Secrets**: All passwords managed through External Secrets  
✅ **RBAC Policies**: Role-based access control enabled  
✅ **Network Policies**: Pod-to-pod communication restrictions  
✅ **TLS/SSL**: Mandatory HTTPS in production  
✅ **Audit Logging**: All critical operations are logged  
✅ **OAuth/OIDC**: Google OAuth integration in production  

### Security Checklist
- [ ] Secret rotation policy defined
- [ ] Network policies applied
- [ ] RBAC rules minimized
- [ ] Audit logs enabled
- [ ] Backup encryption enabled
- [ ] Container image scanning enabled

## 📊 Monitoring and Alerting

### Metrics Collection
- **Node Metrics**: CPU, Memory, Disk, Network
- **Pod Metrics**: Resource usage, restart count
- **Application Metrics**: Custom metrics via ServiceMonitor

### Alert Channels
- **Test**: Local dashboard only
- **PreProd**: Slack notifications
- **Production**: Slack + PagerDuty + Email

### Alert Levels
1. **Critical**: Immediate action required (PagerDuty)
2. **Warning**: Investigation needed (Slack)
3. **Info**: Informational only (Dashboard)

### Sample Alert Rules
```yaml
- alert: HighMemoryUsage
  expr: node_memory_utilization > 0.9
  for: 5m
  labels:
    severity: critical
  annotations:
    summary: "High memory usage detected"
```

## 📸 Screenshots

### ArgoCD Dashboard
![ArgoCD Dashboard](component-screenshots/argocddashboard.png)
*ArgoCD main dashboard - Displaying sync status of all applications*

### Rancher Dashboard
![Rancher Dashboard](component-screenshots/rancherdashboard.png)
*Rancher cluster management screen - Multi-cluster overview*

### Rancher Login
![Rancher Login](component-screenshots/rancherlogin.png)
*Rancher secure login screen*

### Monitoring Alerts

#### CPU Alert
![CPU Alert](component-screenshots/cpualert.png)
*High CPU usage alert example*

#### Memory Alert
![Memory Alert](component-screenshots/memoryalert.png)
*Memory usage alert example*

#### Disk Alert
![Disk Alert](component-screenshots/diskalert.png)
*Disk usage alert example*

### Slack Integration
![Slack Alerts](component-screenshots/slackgetalerted.png)
*Alert notifications sent to Slack channel*

## 🔄 CI/CD Pipeline

### GitOps Workflow
1. Developer creates PR with changes
2. PR review and approval
3. Merge to main branch
4. ArgoCD detects changes
5. Automatic sync to cluster
6. Health checks and rollback if needed

### Branch Strategy
- `main`: Production deployments
- `preprod`: PreProd deployments
- `test`: Test deployments
- `feature/*`: Feature development

## 🛠 Troubleshooting

### Common Issues

#### ArgoCD Sync Failures
```bash
# Check sync status
kubectl get applications -n argocd

# Manual sync
argocd app sync APP_NAME

# Force sync
argocd app sync APP_NAME --force
```

#### Secret Not Found
```bash
# Check external secret status
kubectl get externalsecrets -A

# Manual check from Secret Manager
gcloud secrets list
gcloud secrets versions access latest --secret="SECRET_NAME"
```

#### Pod CrashLoopBackOff
```bash
# Check pod logs
kubectl logs POD_NAME -n NAMESPACE --previous

# Check events
kubectl describe pod POD_NAME -n NAMESPACE
```

## 📚 Resources

### Official Documentation
- [ArgoCD Documentation](https://argo-cd.readthedocs.io/)
- [Rancher Documentation](https://rancher.com/docs/)
- [Prometheus Documentation](https://prometheus.io/docs/)
- [External Secrets Operator](https://external-secrets.io/)

### Contact and Support
- **Repository Owner**: Platform Team
- **Slack Channel**: #platform-support
- **Email**: platform-team@example.com

## 📝 License

This project is created for internal company use. All rights reserved.

---

**Last Updated**: 2025-09-03  
**Version**: 1.0.0  
**Maintainer**: Platform Engineering Team
