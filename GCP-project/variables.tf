variable "project_id" {
  type        = string
  description = "GCP project id"
}

variable "region" {
  type        = string
  description = "GCP region"
  default     = "us-central1"
}

variable "zone" {
  type        = string
  description = "GCP zone"
  default     = "us-central1-a"
}

variable "vpc_name" {
    type        = string
    description = "VPC network"
    default     = "my-vpc-network"
}
variable "instance_count" {
    type = number
    default = 2
}

variable "bucket_name" {
    type = string
    default = "app-storage-bucket-1"
}
variable "machine_type" {
    type = string
    default = "e2-medium"
}

variable "db_tier" {
    type    = string
    default = "db-f1-micro"
}

variable "db_name" {
    type    = string
    default = "appdb"
}

variable "db_user" {
    type    = string
    default = "appuser"
}
variable "db_password" {
    type    = string
    default = "securepassword"
}
