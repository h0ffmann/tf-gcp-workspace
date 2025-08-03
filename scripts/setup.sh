#!/bin/bash

# Initial setup script for Google Workspace Terraform infrastructure

set -e

SCRIPT_DIR=$(dirname "$0")
ROOT_DIR=$(realpath "${SCRIPT_DIR}/..")

echo "🔧 Setting up Google Workspace Terraform infrastructure..."

# Check dependencies
echo "📋 Checking dependencies..."

# Check Terraform
if ! command -v terraform &> /dev/null; then
    echo "❌ Terraform not found. Installing..."
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        # Ubuntu/Debian
        wget -O- https://apt.releases.hashicorp.com/gpg | gpg --dearmor | sudo tee /usr/share/keyrings/hashicorp-archive-keyring.gpg
        echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
        sudo apt update && sudo apt install terraform
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS
        if command -v brew &> /dev/null; then
            brew tap hashicorp/tap
            brew install hashicorp/tap/terraform
        else
            echo "Please install Homebrew first: https://brew.sh/"
            exit 1
        fi
    else
        echo "Please install Terraform manually: https://learn.hashicorp.com/tutorials/terraform/install-cli"
        exit 1
    fi
fi

# Check Google Cloud CLI
if ! command -v gcloud &> /dev/null; then
    echo "⚠️  Google Cloud CLI not found (recommended but optional)"
    echo "   Install from: https://cloud.google.com/sdk/docs/install"
else
    echo "✅ Google Cloud CLI found"
fi

cd "${ROOT_DIR}"

# Create terraform.tfvars from example if it doesn't exist
if [[ ! -f "terraform.tfvars" ]]; then
    echo "📝 Creating terraform.tfvars from example..."
    cp terraform.tfvars.example terraform.tfvars
    echo "✅ terraform.tfvars created"
else
    echo "✅ terraform.tfvars already exists"
fi

# Initialize Terraform
echo "🏗️  Initializing Terraform..."
terraform init

# Validate configuration
echo "✅ Validating Terraform configuration..."
terraform validate

echo "✅ Setup completed!"
echo ""
echo "📝 Next steps:"
echo "1. Edit terraform.tfvars and set your Google Cloud project ID and OAuth support email:"
echo "   nano terraform.tfvars"
echo ""
echo "2. Deploy the infrastructure:"
echo "   just deploy"
echo ""
echo "3. Create the OAuth Client ID and download client_secret.json as described in the README.md"
echo ""
echo "4. Run the integration test:"
echo "   python scripts/test_integration.py"
echo ""
