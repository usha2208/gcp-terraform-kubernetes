terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 7.0"
    }
  }

  backend "gcs" {
    bucket = "active-cable-448606-g5-tfstate"
    prefix = "gcp-terraform-kubernetes"
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}