variable "project" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "GCP zone"
  type        = string
  default     = "us-central1-a"
}

variable "machine_type" {
  description = "Machine type for VMs"
  type        = string
  default     = "e2-medium"
}

variable "ssh_username" {
  description = "Username for SSH key metadata"
  type        = string
  default     = ""
}

variable "ssh_public_key" {
  description = "Public SSH key string to be added to instance metadata (format: 'ssh-rsa AAAA... user@example.com')"
  type        = string
  default     = ""
}
variable "cloudsql_instance_name" {
  description = "Name of the Cloud SQL instance"
  type        = string
  default     = "tf-cloudsql-postgres"
}

variable "cloudsql_db_name" {
  description = "Name of the default database in Cloud SQL"
  type        = string
  default     = "appdb"
}

variable "cloudsql_db_user" {
  description = "Username for Cloud SQL database"
  type        = string
  default     = "appuser"
}
