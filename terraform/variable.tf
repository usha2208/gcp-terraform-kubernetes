variable "project_id" {
  description = "Existing GCP project ID"
  type        = string
  default     = "active-cable-448606-g5"
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "asia-south1"
}

# variable "db_password" {
#   description = "Password for CloudOps PostgreSQL application user"
#   type        = string
#   sensitive   = true
# }