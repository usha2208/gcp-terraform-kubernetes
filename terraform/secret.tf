data "google_project" "current" {
  project_id = var.project_id
}

resource "google_secret_manager_secret" "cloudops_db_password" {
  secret_id = "cloudops-db-password"

  replication {
    auto {}
  }

  depends_on = [
    google_project_service.apis["secretmanager.googleapis.com"]
  ]
}

resource "google_secret_manager_secret_iam_member" "backend_secret_access" {
  project   = var.project_id
  secret_id = google_secret_manager_secret.cloudops_db_password.secret_id

  role = "roles/secretmanager.secretAccessor"

  member = "principal://iam.googleapis.com/projects/${data.google_project.current.number}/locations/global/workloadIdentityPools/${var.project_id}.svc.id.goog/subject/ns/default/sa/cloudops-backend-sa"
}