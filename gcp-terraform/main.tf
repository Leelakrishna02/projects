terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 4.0"
    }
  }
}
provider "google" {
  project = var.project
  region  = var.region
  zone    = var.zone
}
resource "google_project_service" "serviceusage" {
  project            = var.project
  service            = "serviceusage.googleapis.com"
  disable_on_destroy = false
}
resource "google_project_service" "servicenetworking" {
  project            = var.project
  service            = "servicenetworking.googleapis.com"
  disable_on_destroy = false
  depends_on = [google_project_service.serviceusage]
}
resource "tls_private_key" "ssh" {
  algorithm = "RSA"
  rsa_bits  = 2048
}
locals {
  ssh_user      = var.ssh_username != "" ? var.ssh_username : "tfuser"
  ssh_pub_entry = "${local.ssh_user}:${tls_private_key.ssh.public_key_openssh}"
}
resource "google_compute_network" "vpc" {
  name                    = "tf-vpc"
  auto_create_subnetworks = false
}
resource "google_compute_subnetwork" "public" {
  name          = "tf-public-subnet"
  ip_cidr_range = "10.0.1.0/24"
  region        = var.region
  network       = google_compute_network.vpc.id
}
resource "google_compute_subnetwork" "private" {
  name          = "tf-private-subnet"
  ip_cidr_range = "10.0.2.0/24"
  region        = var.region
  network       = google_compute_network.vpc.id
  private_ip_google_access = true
}
resource "google_compute_firewall" "allow_ssh_public" {
  name    = "allow-ssh-public"
  network = google_compute_network.vpc.name
  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["public-ssh"]
}
resource "google_compute_firewall" "allow_internal" {
  name    = "allow-internal"
  network = google_compute_network.vpc.name

  allow {
    protocol = "all"
  }
  source_ranges = ["10.0.0.0/16"]
}
resource "google_compute_firewall" "allow_http_public" {
  name    = "allow-http-public"
  network = google_compute_network.vpc.name
  allow {
    protocol = "tcp"
    ports    = ["80"]
  }
  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["public-http"]
}
resource "google_compute_router" "router" {
  name    = "tf-router"
  network = google_compute_network.vpc.name
  region  = var.region
}
resource "google_compute_router_nat" "nat" {
  name                               = "tf-cloud-nat"
  router                             = google_compute_router.router.name
  region                             = var.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
}
data "google_compute_image" "debian" {
  family  = "debian-11"
  project = "debian-cloud"
}
resource "google_compute_instance" "public_vm" {
  name         = "tf-public-vm"
  machine_type = var.machine_type
  zone         = var.zone
  tags = ["public-ssh", "public-http"]
  boot_disk {
    initialize_params {
      image = data.google_compute_image.debian.self_link
    }
  }
  network_interface {
    network    = google_compute_network.vpc.id
    subnetwork = google_compute_subnetwork.public.id
    access_config {}
  }
  metadata_startup_script = <<-EOT
    #!/bin/bash
    set -eux
    export DEBIAN_FRONTEND=noninteractive
    apt-get update
    apt-get install -y nginx
    systemctl enable nginx
    systemctl start nginx
    echo '<h1>Welcome from public subnet - tf-public-vm</h1>' > /var/www/html/index.html
    EOT

  metadata = {
    ssh-keys = var.ssh_public_key != "" ? "${local.ssh_user}:${var.ssh_public_key}" : local.ssh_pub_entry
  }
}
resource "google_compute_instance" "private_vm" {
  name         = "tf-private-vm"
  machine_type = var.machine_type
  zone         = var.zone
  boot_disk {
    initialize_params {
      image = data.google_compute_image.debian.self_link
    }
  }
  network_interface {
    network    = google_compute_network.vpc.id
    subnetwork = google_compute_subnetwork.private.id
  }
  metadata = {
    ssh-keys = var.ssh_public_key != "" ? "${local.ssh_user}:${var.ssh_public_key}" : local.ssh_pub_entry
  }
}
resource "google_compute_global_address" "private_ip_address" {
  name          = "private-ip-address"
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = 16
  network       = google_compute_network.vpc.id
}
resource "google_service_networking_connection" "private_vpc_connection" {
  network                 = google_compute_network.vpc.id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.private_ip_address.name]
}
resource "random_password" "db_password" {
  length  = 16
  special = true
}
resource "google_sql_database_instance" "cloudsql" {
  name             = var.cloudsql_instance_name
  database_version = "POSTGRES_15"
  region           = var.region
  deletion_protection = false
  settings {
    tier              = "db-f1-micro"
    availability_type = "REGIONAL"
    ip_configuration {
      ipv4_enabled    = false
      private_network = google_compute_network.vpc.id
    }
    backup_configuration {
      enabled                        = true
      start_time                     = "03:00"
      point_in_time_recovery_enabled = true
      transaction_log_retention_days = 7
    }
    database_flags {
      name  = "max_connections"
      value = "100"
    }

    user_labels = {
      environment = "testing"
      managed_by  = "terraform"
    }
  }
  depends_on = [google_service_networking_connection.private_vpc_connection]
}
resource "google_sql_database" "default" {
  name     = var.cloudsql_db_name
  instance = google_sql_database_instance.cloudsql.name
}
resource "google_sql_user" "db_user" {
  name     = var.cloudsql_db_user
  instance = google_sql_database_instance.cloudsql.name
  password = random_password.db_password.result
}