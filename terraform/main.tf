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
}