# Google Workspace Infrastructure - Terraform Makefile

# Load .env file if it exists
set dotenv-load := true

# Default target

## Show this help message
help:
	@echo "🏗️  Google Workspace Infrastructure - Terraform"
	@echo ""
	@echo "Infrastructure Lifecycle:"
	@echo "  setup      - Initial environment setup and dependencies"
	@echo "  plan       - Preview infrastructure changes"
	@echo "  deploy     - Deploy/update infrastructure"
	@echo "  destroy    - Destroy all infrastructure resources"
	@echo "  health     - Run comprehensive health check"
	@echo ""
	@echo "Development:"
	@echo "  init       - Initialize Terraform"
	@echo "  validate   - Validate Terraform configuration"
	@echo "  fmt        - Format Terraform code"
	@echo "  clean      - Clean temporary files"
	@echo ""
	@echo "Information:"
	@echo "  status     - Show infrastructure status"
	@echo "  outputs    - Show all outputs"
	@echo ""
	@echo "Testing:"
	@echo "  test       - Run the Python integration test using a virtual environment"

## Initial environment setup and dependencies
setup:
	@echo "🔧 Setting up infrastructure environment..."
	@./scripts/setup.sh

## Initialize Terraform
init:
	@echo "📦 Initializing Terraform..."
	@terraform init

## Validate Terraform configuration
validate:
	@echo "✅ Validating configuration..."
	@terraform validate

## Preview infrastructure changes
plan:
	@echo "📋 Generating infrastructure plan..."
	@terraform plan

## Deploy/update infrastructure
deploy:
	@echo "🚀 Deploying infrastructure..."
	@./scripts/deploy.sh

apply: deploy

## Destroy all infrastructure resources
destroy:
	@echo "🗑️  Destroying infrastructure..."
	@./scripts/destroy.sh

## Clean temporary files
clean:
	@echo "🧹 Cleaning temporary files..."
	@rm -rf .terraform .terraform.lock.hcl terraform.tfstate* service-account-credentials.json .venv __pycache__ scripts/__pycache__

## Save credentials to file
save-credentials:
	@terraform output -raw google_application_credentials_json > credentials.json 2>/dev/null || echo "❌ No credentials available"

## Run comprehensive health check
health:
	@echo "🩺 Running health check..."
	@./scripts/health-check.sh

## Show infrastructure status
status:
	@echo "📊 Infrastructure status:"
	@terraform show

## Show all outputs
outputs:
	@echo "📤 Infrastructure outputs:"
	@terraform output

## Format Terraform code
fmt:
	@echo "🎨 Formatting Terraform code..."
	@terraform fmt -recursive

# ============================================================================
# PYTHON INTEGRATION TESTING
# ============================================================================

# Check for uv
_check_uv:
    @if ! command -v uv &> /dev/null; then \
        echo "❌ uv not found. Please install it: https://github.com/astral-sh/uv"; \
        exit 1; \
    fi

# Create Python virtual environment if it doesn't exist
venv:
    @if [ ! -d ".venv" ]; then \
        echo "🐍 Creating Python virtual environment..."; \
        python3 -m venv .venv; \
    else \
        echo "🐍 Virtual environment already exists."; \
    fi

# Install Python dependencies using uv
install: venv
    @echo "📦 Installing Python dependencies with uv..."
    @uv pip install -r requirements.txt

# Run the integration test
test: install
    @echo "🧪 Running integration test..."
    @if [ -z "$GOOGLE_DOC_ID" ]; then \
        echo "⚠️ GOOGLE_DOC_ID is not set. Skipping document-specific test."; \
    fi
    @.venv/bin/python scripts/test_integration.py
