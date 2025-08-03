# Google Workspace Infrastructure - Outputs

# Basic information
output "project_id" {
  description = "The Google Cloud project ID"
  value       = var.project_id
}

output "environment" {
  description = "The deployment environment"
  value       = var.environment
}

output "region" {
  description = "The Google Cloud region"
  value       = var.region
}

# Service Account Information
output "service_account_email" {
  description = "Email address of the service account - clients should share documents with this email"
  value       = google_service_account.workspace_service_account.email
}

output "service_account_id" {
  description = "The service account ID"
  value       = google_service_account.workspace_service_account.account_id
}

output "service_account_name" {
  description = "The fully qualified name of the service account"
  value       = google_service_account.workspace_service_account.name
}

# Credentials file path
output "credentials_file_path" {
  description = "Path to the generated service account credentials file"
  value       = local_file.service_account_credentials.filename
}

# Enabled APIs
output "enabled_apis" {
  description = "List of enabled Google Cloud APIs"
  value       = local.apis_to_enable
}

# Metadata
output "infra_version" {
  description = "Infrastructure version"
  value       = "1.0.0"
}

output "created_at" {
  description = "Timestamp when the infrastructure was created"
  value       = timestamp()
}

# Helper outputs for application configuration
output "workspace_config_summary" {
  description = "Summary of workspace configuration for easy reference"
  value = {
    project_id            = var.project_id
    environment           = var.environment
    service_account_email = google_service_account.workspace_service_account.email
    credentials_file      = local_file.service_account_credentials.filename
    enabled_apis          = local.apis_to_enable
  }
}
