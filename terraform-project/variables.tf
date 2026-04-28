variable "project_id" {
  description = "GCP Project ID"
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
variable "vpc_name" {
  description = "VPC network"
  type        = string
}
variable "subnet_name" {
  description = "The name of the subnet"
  type        = string
}
variable "internal_cidr" {
  description = "CIDR block"
  type        = string
}

variable "network_name" {
  description = "Name of the VPC network"
  type        = string
  default     = "main-network"
}

variable "subnet_cidr" {
  description = "CIDR range for the subnet"
  type        = string
  default     = "10.10.0.0/16"
}


variable "gke_cluster_name" {
  description = "Name of the GKE cluster"
  type        = string
  default     = "main-gke-cluster"
}

variable "gke_node_count" {
  description = "Number of nodes"
  type        = number
  default     = 3
}

variable "gke_machine_type" {
  description = "Machine type"
  type        = string
  default     = "e2-standard-2"
}

variable "db_instance_name" {
  description = "Cloud SQL instance"
  type        = string
  default     = "main-sql-instance"
}

variable "db_version" {
  description = "Database version"
  type        = string
  default     = "POSTGRES_14"
}

variable "db_tier" {
  description = "database instance"
  type        = string
  default     = "db-f1-micro"
}

variable "db_name" {
  description = "Name of the database"
  type        = string
  default     = "main-database"
}

variable "db_username" {
  description = "Database username"
  type        = string
  sensitive   = true
}

variable "db_password" {
  description = "Database password"
  type        = string
  sensitive   = true
}
