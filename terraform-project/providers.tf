terraform {
  required_version = ">= 1.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 4.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }

  backend "gcs" {
    # Configure backend at init time with -backend-config
    # e.g. terraform init -backend-config="bucket=YOUR_BUCKET" -backend-config="prefix=terraform/state"
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}
