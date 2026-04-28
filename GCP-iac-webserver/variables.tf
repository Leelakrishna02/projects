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

variable "network_name" {
  description = "VPC name"
  type        = string
  default     = "iac-vpc"
}

variable "subnet_name" {
  description = "Subnet name"
  type        = string
  default     = "iac-subnet"
}

variable "git_repo" {
  description = "Git URL of this repo (used by VM startup script to clone ansible playbooks)"
  type        = string
  default     = ""
}

variable "instance_name" {
  description = "VM name"
  type        = string
  default     = "iac-webserver"
}
