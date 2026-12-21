
# Create a GKE Standard cluster for the CloudOps application
resource "google_container_cluster" "cloudops_gke" {
  name     = "cloudops-gke"
  location = "asia-south1-a"

  # Reuse the existing VPC and subnet from main.tf
  network    = google_compute_network.cloudops_vpc.id
  subnetwork = google_compute_subnetwork.cloudops_subnet.id

  # Reuse the existing secondary IP ranges
  ip_allocation_policy {
    cluster_secondary_range_name  = "gke-pods"
    services_secondary_range_name = "gke-services"
  }

  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }
    secret_manager_config {
    enabled = true
  }

  # Manage the worker nodes in a separate node pool
  remove_default_node_pool = true
  initial_node_count       = 1

  # Allow cleanup of this learning cluster with Terraform
  deletion_protection = false

  depends_on = [
    google_project_service.apis["container.googleapis.com"]
  ]
}

# Dedicated identity for GKE worker nodes
resource "google_service_account" "gke_nodes" {
  account_id   = "cloudops-gke-nodes"
  display_name = "CloudOps GKE Node Service Account"
}

# Allow worker nodes to pull images from Artifact Registry
resource "google_project_iam_member" "gke_artifact_reader" {
  project = var.project_id
  role    = "roles/artifactregistry.reader"
  member  = "serviceAccount:${google_service_account.gke_nodes.email}"
}

# Allow worker nodes to write logs and metrics
resource "google_project_iam_member" "gke_log_writer" {
  project = var.project_id
  role    = "roles/logging.logWriter"
  member  = "serviceAccount:${google_service_account.gke_nodes.email}"
}

resource "google_project_iam_member" "gke_metric_writer" {
  project = var.project_id
  role    = "roles/monitoring.metricWriter"
  member  = "serviceAccount:${google_service_account.gke_nodes.email}"
}

resource "google_project_iam_member" "gke_monitoring_viewer" {
  project = var.project_id
  role    = "roles/monitoring.viewer"
  member  = "serviceAccount:${google_service_account.gke_nodes.email}"
}

# Create a single worker node pool
resource "google_container_node_pool" "cloudops_nodes" {
  name     = "cloudops-node-pool"
  location = google_container_cluster.cloudops_gke.location
  cluster  = google_container_cluster.cloudops_gke.name

  node_count = 1

  node_config {
    machine_type = "e2-medium"
    disk_size_gb = 30
    disk_type    = "pd-standard"

    service_account = google_service_account.gke_nodes.email

    # Enables the GKE metadata server so pods can use Workload Identity credentials.
    workload_metadata_config {
      mode = "GKE_METADATA"
    }

    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform"
    ]
  }

  depends_on = [
    google_project_iam_member.gke_artifact_reader,
    google_project_iam_member.gke_log_writer,
    google_project_iam_member.gke_metric_writer,
    google_project_iam_member.gke_monitoring_viewer
  ]
}
