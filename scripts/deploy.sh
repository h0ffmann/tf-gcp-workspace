#!/bin/bash

# Script to deploy Google Workspace infrastructure using Terraform

set -e

SCRIPT_DIR=$(dirname "$0")
ROOT_DIR=$(realpath "${SCRIPT_DIR}/..")

echo "🚀 Deploying Google Workspace infrastructure with Terraform..."

cd "${ROOT_DIR}"

# Check if terraform.tfvars exists
if [[ ! -f "terraform.tfvars" ]]; then
    echo "❌ terraform.tfvars not found."
    echo "   Copy terraform.tfvars.example to terraform.tfvars and configure your project ID:"
    echo "   cp terraform.tfvars.example terraform.tfvars"
    echo "   # Then edit terraform.tfvars with your project ID"
    exit 1
fi

# Check if project_id is configured
if ! grep -q "^project_id" terraform.tfvars || grep -q "your-gcp-project-id" terraform.tfvars; then
    echo "❌ Project ID not configured in terraform.tfvars"
    echo "   Please set your Google Cloud project ID in terraform.tfvars"
    exit 1
fi

# Initialize Terraform if needed
if [[ ! -d ".terraform" ]]; then
    echo "📦 Initializing Terraform..."
    terraform init
fi

# Validate configuration
echo "✅ Validating Terraform configuration..."
terraform validate

# Show plan
echo "📋 Terraform execution plan:"
terraform plan

# Ask for confirmation
echo ""
read -p "🤔 Continue with deployment? (y/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "❌ Deployment cancelled."
    exit 1
fi

# Apply changes
echo "⏳ Applying Terraform configuration..."
terraform apply -auto-approve

# Show important outputs
echo "✅ Deployment completed!"
echo ""
echo "📧 Service Account Email (share documents with this email):"
terraform output service_account_email
echo ""
echo "📁 Credentials saved to:"
terraform output credentials_file_path
echo ""
echo "💡 To see all outputs:"
echo "terraform output"
echo ""
echo "🔗 Next steps:"
echo "1. Share Google Docs/Sheets/Drive folders with the service account email above"
echo "2. Test access: python scripts/test_integration.py"
