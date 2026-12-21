resource "google_secret_manager_secret" "cloudops_db_password" {
  secret_id = "cloudops-db-password"

  replication {
    auto {}
  }

  depends_on = [
    google_project_service.apis["secretmanager.googleapis.com"]
  ]
}