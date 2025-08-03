#!/bin/bash

# Health check script for Google Workspace Terraform infrastructure

set -e

SCRIPT_DIR=$(dirname "$0")
INFRA_DIR=$(realpath "${SCRIPT_DIR}/..")

echo "🏥 Health check for Google Workspace Terraform infrastructure..."
echo ""

# Function for status
print_status() {
    if [[ $1 -eq 0 ]]; then
        echo "✅ $2"
    else
        echo "❌ $2"
    fi
}

# Function to check if command exists
check_command() {
    if command -v "$1" &> /dev/null; then
        echo "  ✅ $1 $(command -v "$1")"
        return 0
    else
        echo "  ❌ $1 not found"
        return 1
    fi
}

# Check system dependencies
echo "🔧 Checking system dependencies..."
DEPS_OK=0
check_command "terraform" || DEPS_OK=1
check_command "gcloud" || echo "  ⚠️  gcloud CLI not found (optional but recommended)"

print_status $DEPS_OK "System dependencies"
echo ""

# Check Terraform configuration
echo "🏗️  Checking Terraform configuration..."
cd "${INFRA_DIR}"

CONFIG_OK=0

# Check if terraform.tfvars exists
if [[ -f "terraform.tfvars" ]]; then
    echo "  ✅ terraform.tfvars found"
    
    # Check if project_id is set
    if grep -q "^project_id" terraform.tfvars && ! grep -q "your-gcp-project-id" terraform.tfvars; then
        PROJECT_ID=$(grep "^project_id" terraform.tfvars | sed 's/project_id[[:space:]]*=[[:space:]]*"//' | sed 's/".*//')
        echo "  ✅ Project ID configured: $PROJECT_ID"
    else
        echo "  ❌ Project ID not properly configured"
        CONFIG_OK=1
    fi

    # Check if oauth_support_email is set
    if grep -q "^oauth_support_email" terraform.tfvars && ! grep -q "your-email@example.com" terraform.tfvars; then
        echo "  ✅ OAuth support email configured"
    else
        echo "  ❌ OAuth support email not properly configured"
        CONFIG_OK=1
    fi
else
    echo "  ❌ terraform.tfvars not found"
    CONFIG_OK=1
fi

# Check if Terraform is initialized
if [[ -d ".terraform" ]]; then
    echo "  ✅ Terraform initialized"
else
    echo "  ⚠️  Terraform not initialized (run: terraform init)"
    CONFIG_OK=1
fi

# Validate Terraform configuration
if terraform validate &>/dev/null; then
    echo "  ✅ Terraform configuration valid"
else
    echo "  ❌ Terraform configuration invalid"
    CONFIG_OK=1
fi

print_status $CONFIG_OK "Terraform configuration"
echo ""

# Check infrastructure state
echo "🏗️  Checking infrastructure state..."
STATE_OK=0

if [ -f "terraform.tfstate" ]; then
    echo "  ✅ Terraform state found"
    
    # Check if infrastructure is deployed by checking for resources in the state
    if [ "$(terraform show -json | jq '.values.root_module.resources | length')" -gt 0 ]; then
        echo "  ✅ Infrastructure deployed (resources found in state)"
    else
        echo "  ⚠️  Infrastructure not deployed"
        STATE_OK=1
    fi
else
    echo "  ⚠️  No Terraform state found (infrastructure not deployed)"
    STATE_OK=1
fi

print_status $STATE_OK "Infrastructure state"
echo ""

# Check for manual configuration files
echo "🔑 Checking for required credentials..."
CREDS_OK=0
if [ -f "client_secret.json" ]; then
    echo "  ✅ client_secret.json found"
else
    echo "  ❌ client_secret.json not found. Please download it from the Google Cloud Console."
    CREDS_OK=1
fi
print_status $CREDS_OK "OAuth credentials"
echo ""

# Check Google Cloud authentication
echo "🔐 Checking Google Cloud authentication..."
AUTH_OK=0

if gcloud auth list --filter=status:ACTIVE --format="value(account)" &>/dev/null; then
    ACTIVE_ACCOUNT=$(gcloud auth list --filter=status:ACTIVE --format="value(account)")
    echo "  ✅ Active GCloud account: $ACTIVE_ACCOUNT"
    
    # Check project access
    if [[ -n "$PROJECT_ID" ]] && gcloud projects describe "$PROJECT_ID" &>/dev/null; then
        echo "  ✅ Access to project: $PROJECT_ID"
    elif [[ -n "$PROJECT_ID" ]]; then
        echo "  ❌ Cannot access project: $PROJECT_ID"
        AUTH_OK=1
    fi
else
    echo "  ❌ No active Google Cloud authentication"
    echo "      Run: gcloud auth login"
    AUTH_OK=1
fi

print_status $AUTH_OK "Google Cloud authentication"
echo ""

# Summary
echo "📊 Health check summary:"
TOTAL_ISSUES=$((DEPS_OK + CONFIG_OK + STATE_OK + CREDS_OK + AUTH_OK))

if [[ $TOTAL_ISSUES -eq 0 ]]; then
    echo "🎉 All systems are healthy!"
    echo ""
    echo "📋 Available commands:"
    echo "  terraform plan     # Preview changes"
    echo "  terraform apply    # Deploy changes"
    echo "  terraform output   # Show outputs"
    echo "  terraform destroy  # Destroy infrastructure"
else
    echo "⚠️  Found $TOTAL_ISSUES issue(s)"
    echo ""
    echo "🔧 Suggested fixes:"
    [[ $DEPS_OK -ne 0 ]] && echo "  - Install missing dependencies (terraform, gcloud)"
    [[ $CONFIG_OK -ne 0 ]] && echo "  - Configure terraform.tfvars and run: terraform init"
    [[ $STATE_OK -ne 0 ]] && echo "  - Deploy infrastructure: terraform apply"
    [[ $CREDS_OK -ne 0 ]] && echo "  - Download client_secret.json from the Google Cloud Console"
    [[ $AUTH_OK -ne 0 ]] && echo "  - Authenticate: gcloud auth login"
fi

exit $TOTAL_ISSUES
