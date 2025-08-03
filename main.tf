# Google Workspace Infrastructure - Terraform
# This module configures Google Cloud resources for Google Workspace integration

# Configure the Google Cloud Provider
provider "google" {
  project = var.project_id
  region  = var.region
}

provider "google-beta" {
  project = var.project_id
  region  = var.region
}

# Local values for resource naming
locals {
  base_resource_name = "google-workspace-${var.environment}"
  
  apis_to_enable = [
    "docs.googleapis.com",
    "sheets.googleapis.com", 
    "drive.googleapis.com",
    "iam.googleapis.com",
    "iamcredentials.googleapis.com"
  ]
}

# ============================================================================
# DATA SOURCES
# ============================================================================

# Get project information
data "google_project" "current" {
  project_id = var.project_id
}

# ============================================================================
# ENABLE GOOGLE CLOUD APIS
# ============================================================================

resource "google_project_service" "workspace_apis" {
  for_each = toset(local.apis_to_enable)
  
  project = var.project_id
  service = each.value

  disable_dependent_services = false
  disable_on_destroy        = false
}

# ============================================================================
# SERVICE ACCOUNT FOR DOCUMENT ACCESS
# ============================================================================

resource "google_service_account" "workspace_service_account" {
  account_id   = var.service_account_name
  display_name = "Google Workspace Document Access"
  description  = "Service account for accessing Google Workspace documents shared by clients"
  project      = var.project_id

  depends_on = [
    google_project_service.workspace_apis
  ]
}

# Generate service account key for local credentials
resource "google_service_account_key" "workspace_sa_key" {
  service_account_id = google_service_account.workspace_service_account.name
  public_key_type    = "TYPE_X509_PEM_FILE"
}

# Save credentials to local file
resource "local_file" "service_account_credentials" {
  content  = base64decode(google_service_account_key.workspace_sa_key.private_key)
  filename = "${path.root}/service-account-credentials.json"

  depends_on = [google_service_account_key.workspace_sa_key]
}

# ============================================================================
# IAM PERMISSIONS FOR GOOGLE WORKSPACE APIS
# ============================================================================

# Note: Service accounts don't need project-level roles for Workspace APIs
# Access is granted when clients share documents with the service account email
# These roles are for any project-level operations if needed

resource "google_project_iam_member" "service_account_token_creator" {
  project = var.project_id
  role    = "roles/iam.serviceAccountTokenCreator"
  member  = "serviceAccount:${google_service_account.workspace_service_account.email}"

  depends_on = [google_project_service.workspace_apis]
}
