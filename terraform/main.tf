resource "google_compute_network" "cloudops_vpc" {
  name                    = "cloudops-vpc"
  auto_create_subnetworks = false
   depends_on = [
    google_project_service.apis["compute.googleapis.com"]
  ]
}