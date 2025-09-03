#!/bin/bash

# GCP Secret Manager Setup Script for External Secrets Operator
# This script creates all necessary secrets in GCP Secret Manager

set -e

# Configuration
PROJECT_ID="${GCP_PROJECT_ID:-YOUR-GCP-PROJECT-ID}"
REGION="${GCP_REGION:-us-central1}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}Starting GCP Secret Manager setup...${NC}"
echo "Project ID: $PROJECT_ID"
echo "Region: $REGION"
echo ""

# Function to create a secret if it doesn't exist
create_secret() {
    local SECRET_NAME=$1
    local SECRET_VALUE=$2
    local DESCRIPTION=$3
    
    if gcloud secrets describe "$SECRET_NAME" --project="$PROJECT_ID" >/dev/null 2>&1; then
        echo -e "${YELLOW}Secret $SECRET_NAME already exists, skipping...${NC}"
    else
        echo -e "${GREEN}Creating secret: $SECRET_NAME${NC}"
        echo -n "$SECRET_VALUE" | gcloud secrets create "$SECRET_NAME" \
            --data-file=- \
            --replication-policy="automatic" \
            --project="$PROJECT_ID" \
            --labels="managed-by=external-secrets,environment=$4"
        
        if [ -n "$DESCRIPTION" ]; then
            gcloud secrets update "$SECRET_NAME" \
                --update-labels="description=$DESCRIPTION" \
                --project="$PROJECT_ID"
        fi
    fi
}

# Generate random passwords
generate_password() {
    openssl rand -base64 32 | tr -d "=+/" | cut -c1-25
}

echo -e "${GREEN}Creating Test Environment Secrets...${NC}"
# Test Environment
create_secret "argocd-test-admin-password" "$(generate_password)" "ArgoCD admin password for test" "test"
create_secret "grafana-test-admin-password" "admin" "Grafana admin password for test" "test"
create_secret "grafana-test-admin-user" "admin" "Grafana admin user for test" "test"
create_secret "grafana-test-secret-key" "$(generate_password)" "Grafana secret key for test" "test"
create_secret "alertmanager-test-slack-api-url" "https://hooks.slack.com/services/CHANGE_ME" "Slack API URL for test" "test"
create_secret "alertmanager-test-slack-webhook-url" "https://hooks.slack.com/services/CHANGE_ME" "Slack webhook URL for test" "test"

echo -e "${GREEN}Creating PreProd Environment Secrets...${NC}"
# PreProd Environment
create_secret "argocd-preprod-admin-password" "$(generate_password)" "ArgoCD admin password for preprod" "preprod"
create_secret "argocd-preprod-server-secretkey" "$(generate_password)" "ArgoCD server secret key for preprod" "preprod"
create_secret "github-preprod-token" "ghp_CHANGE_ME" "GitHub token for preprod" "preprod"
create_secret "github-preprod-username" "git" "GitHub username for preprod" "preprod"
create_secret "rancher-preprod-bootstrap-password" "$(generate_password)" "Rancher bootstrap password for preprod" "preprod"
create_secret "s3-preprod-access-key" "CHANGE_ME" "S3 access key for preprod backups" "preprod"
create_secret "s3-preprod-secret-key" "CHANGE_ME" "S3 secret key for preprod backups" "preprod"
create_secret "grafana-preprod-admin-password" "$(generate_password)" "Grafana admin password for preprod" "preprod"
create_secret "grafana-preprod-admin-user" "admin" "Grafana admin user for preprod" "preprod"
create_secret "grafana-preprod-secret-key" "$(generate_password)" "Grafana secret key for preprod" "preprod"
create_secret "alertmanager-preprod-slack-api-url" "https://hooks.slack.com/services/CHANGE_ME" "Slack API URL for preprod" "preprod"
create_secret "alertmanager-preprod-slack-webhook-url" "https://hooks.slack.com/services/CHANGE_ME" "Slack webhook URL for preprod" "preprod"
create_secret "alertmanager-preprod-slack-channel" "#alerts-preprod" "Slack channel for preprod" "preprod"

echo -e "${GREEN}Creating Production Environment Secrets...${NC}"
# Production Environment
create_secret "argocd-prod-admin-password" "$(generate_password)" "ArgoCD admin password for production" "prod"
create_secret "argocd-prod-server-secretkey" "$(generate_password)" "ArgoCD server secret key for production" "prod"
create_secret "argocd-prod-google-client-id" "CHANGE_ME.apps.googleusercontent.com" "Google OAuth client ID for ArgoCD" "prod"
create_secret "argocd-prod-google-client-secret" "CHANGE_ME" "Google OAuth client secret for ArgoCD" "prod"
create_secret "github-prod-token" "ghp_CHANGE_ME" "GitHub token for production" "prod"
create_secret "github-prod-username" "git" "GitHub username for production" "prod"
create_secret "rancher-prod-bootstrap-password" "$(generate_password)" "Rancher bootstrap password for production" "prod"
create_secret "s3-prod-access-key" "CHANGE_ME" "S3 access key for production backups" "prod"
create_secret "s3-prod-secret-key" "CHANGE_ME" "S3 secret key for production backups" "prod"
create_secret "s3-prod-bucket-name" "rancher-backup-prod" "S3 bucket name for production" "prod"
create_secret "s3-prod-region" "us-central1" "S3 region for production" "prod"
create_secret "grafana-prod-admin-password" "$(generate_password)" "Grafana admin password for production" "prod"
create_secret "grafana-prod-admin-user" "admin" "Grafana admin user for production" "prod"
create_secret "grafana-prod-secret-key" "$(generate_password)" "Grafana secret key for production" "prod"
create_secret "grafana-prod-db-host" "postgres.example.com:5432" "Grafana database host for production" "prod"
create_secret "grafana-prod-db-user" "grafana" "Grafana database user for production" "prod"
create_secret "grafana-prod-db-password" "$(generate_password)" "Grafana database password for production" "prod"
create_secret "grafana-prod-google-client-id" "CHANGE_ME.apps.googleusercontent.com" "Google OAuth client ID for Grafana" "prod"
create_secret "grafana-prod-google-client-secret" "CHANGE_ME" "Google OAuth client secret for Grafana" "prod"
create_secret "alertmanager-prod-slack-api-url" "https://hooks.slack.com/services/CHANGE_ME" "Slack API URL for production" "prod"
create_secret "alertmanager-prod-slack-webhook-url" "https://hooks.slack.com/services/CHANGE_ME" "Slack webhook URL for production" "prod"
create_secret "alertmanager-prod-pagerduty-service-key" "CHANGE_ME" "PagerDuty service key for production" "prod"
create_secret "alertmanager-prod-pagerduty-routing-key" "CHANGE_ME" "PagerDuty routing key for production" "prod"
create_secret "prometheus-prod-remote-write-username" "prometheus" "Prometheus remote write username" "prod"
create_secret "prometheus-prod-remote-write-password" "$(generate_password)" "Prometheus remote write password" "prod"
create_secret "prometheus-prod-remote-write-url" "https://prometheus-remote.example.com/api/v1/write" "Prometheus remote write URL" "prod"

echo ""
echo -e "${GREEN}Secret creation completed!${NC}"
echo ""
echo -e "${YELLOW}IMPORTANT: Please update the following secrets with real values:${NC}"
echo "  - All Slack webhook URLs"
echo "  - GitHub tokens"
echo "  - Google OAuth client IDs and secrets"
echo "  - S3/GCS backup credentials"
echo "  - PagerDuty keys"
echo "  - Database connection details"
echo ""
echo "To update a secret, use:"
echo "  echo -n 'new-value' | gcloud secrets versions add SECRET_NAME --data-file=-"