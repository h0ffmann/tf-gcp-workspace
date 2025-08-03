# Google Workspace Infrastructure - Variables

variable "project_id" {
  description = "The Google Cloud project ID"
  type        = string
  validation {
    condition     = length(var.project_id) > 0
    error_message = "Project ID cannot be empty."
  }
}

variable "region" {
  description = "The default Google Cloud region"
  type        = string
  default     = "us-central1"
  validation {
    condition = contains([
      "us-central1", "us-east1", "us-west1", "us-west2", "us-west3", "us-west4",
      "europe-central2", "europe-north1", "europe-west1", "europe-west2", 
      "europe-west3", "europe-west4", "europe-west6", "asia-east1", 
      "asia-northeast1", "asia-south1", "asia-southeast1"
    ], var.region)
    error_message = "Region must be a valid Google Cloud region."
  }
}

variable "environment" {
  description = "The deployment environment (dev, staging, prod)"
  type        = string
  default     = "dev"
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be one of: dev, staging, prod."
  }
}

variable "labels" {
  description = "Labels to apply to all resources"
  type        = map(string)
  default = {
    managed_by = "terraform"
    purpose    = "google-workspace-integration"
  }
}

variable "enable_apis" {
  description = "Whether to enable the required Google Cloud APIs"
  type        = bool
  default     = true
}

variable "create_service_account_key" {
  description = "Whether to create a service account key (not recommended for production)"
  type        = bool
  default     = true
}

variable "service_account_name" {
  description = "The name of the service account to be created."
  type        = string
  default     = "g-workspace-doc-access"
}

variable "secret_labels" {
  description = "Additional labels for Secret Manager secrets"
  type        = map(string)
  default     = {}
}
