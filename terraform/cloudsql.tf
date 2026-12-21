
# Reserve an internal IP range for Google-managed services.
resource "google_compute_global_address" "cloudsql_private_range" {
  name          = "cloudops-cloudsql-private-range"
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = 16
  network       = google_compute_network.cloudops_vpc.id
}

# Establish private services access to our existing VPC.
resource "google_service_networking_connection" "cloudsql_private_connection" {
  network                 = google_compute_network.cloudops_vpc.id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.cloudsql_private_range.name]

  depends_on = [
    google_project_service.apis["servicenetworking.googleapis.com"]
  ]
}

# Create a PostgreSQL database instance.
resource "google_sql_database_instance" "cloudops_postgres" {
  name             = "cloudops-postgres"
  region           = var.region
  database_version = "POSTGRES_16"

  deletion_protection = true

  settings {
    tier              = "db-f1-micro"
    edition           = "ENTERPRISE"
    availability_type = "ZONAL"
    disk_size         = 10
    disk_type         = "PD_HDD"

    ip_configuration {
      ipv4_enabled    = false
      private_network = google_compute_network.cloudops_vpc.id
    }
  }

  depends_on = [
    google_service_networking_connection.cloudsql_private_connection,
    google_project_service.apis["sqladmin.googleapis.com"]
  ]
}

# Create the application database.
resource "google_sql_database" "incidents" {
  name     = "incidents"
  instance = google_sql_database_instance.cloudops_postgres.name
}

resource "google_sql_user" "cloudops_app" {
  name                = "cloudops_app"
  instance            = google_sql_database_instance.cloudops_postgres.name
  type                = "BUILT_IN"
  password_wo         = var.db_password
  password_wo_version = 1
}