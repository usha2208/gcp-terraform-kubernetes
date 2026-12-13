resource "google_compute_network" "cloudops_vpc" {
  name                    = "cloudops-vpc"
  auto_create_subnetworks = false
  depends_on = [
    google_project_service.apis["compute.googleapis.com"]
  ]
}

# Subnet for CloudOps GKE workloads
resource "google_compute_subnetwork" "cloudops_subnet" {
  name          = "cloudops-subnet"
  ip_cidr_range = "10.10.0.0/24"
  region        = var.region
  network       = google_compute_network.cloudops_vpc.id

  private_ip_google_access = true

  # Secondary IP range for GKE Pods
  secondary_ip_range {
    range_name    = "gke-pods"
    ip_cidr_range = "10.20.0.0/16"
  }

  # Secondary IP range for GKE Services
  secondary_ip_range {
    range_name    = "gke-services"
    ip_cidr_range = "10.30.0.0/20"
  }
}

//creating artificat registry for docker images
resource "google_artifact_registry_repository" "cloudops_repo" {
  location      = var.region
  repository_id = "cloudops-docker"
  description   = "Docker images for CloudOps application"
  format        = "DOCKER"

  depends_on = [
    google_project_service.apis["artifactregistry.googleapis.com"]
  ]
}