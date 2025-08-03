#!/bin/bash

# Script to destroy Google Workspace Terraform infrastructure

set -e

SCRIPT_DIR=$(dirname "$0")
INFRA_DIR=$(realpath "${SCRIPT_DIR}/..")

echo "🗑️  Destroying Google Workspace Terraform infrastructure..."

cd "${INFRA_DIR}"

# Check if terraform.tfvars exists
if [[ ! -f "terraform.tfvars" ]]; then
    echo "❌ terraform.tfvars not found. Nothing to destroy."
    exit 1
fi

# Check if Terraform state exists
if [[ ! -f "terraform.tfstate" && ! -f ".terraform/terraform.tfstate" ]]; then
    echo "❌ No Terraform state found. Nothing to destroy."
    exit 1
fi

# Show what will be destroyed
echo "📋 Resources that will be destroyed:"
terraform plan -destroy

echo ""
echo "⚠️  WARNING: This action will permanently destroy ALL created resources!"
echo "This includes:"
echo "- The OAuth consent screen configuration"
echo "- Enabled APIs will remain enabled (for safety)"
echo ""

# Double confirmation
read -p "🤔 Are you sure you want to destroy everything? Type 'DESTROY' to confirm: " confirmation

if [[ "$confirmation" != "DESTROY" ]]; then
    echo "❌ Destruction cancelled."
    exit 1
fi

echo "⏳ Destroying infrastructure..."
terraform destroy -auto-approve

echo "✅ Infrastructure destroyed!"
echo ""
echo "🧹 Cleanup completed. The following items were preserved:"
echo "- Google Cloud APIs (they remain enabled for safety)"
echo "- terraform.tfvars (configuration file)"
echo "- Terraform state backup files"
echo ""
echo "💡 To completely clean up:"
echo "- Manually disable APIs if no longer needed"
echo "- Remove terraform.tfvars if desired"
echo "- Remove .terraform/ directory if desired"
