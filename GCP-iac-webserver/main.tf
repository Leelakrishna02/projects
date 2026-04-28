terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
  required_version = ">= 1.2.0"
}

provider "google" {
  project = var.project
  region  = var.region
  zone    = var.zone
}

resource "google_compute_network" "vpc" {
  name                    = var.network_name
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "subnet" {
  name          = var.subnet_name
  ip_cidr_range = "10.10.0.0/16"
  region        = var.region
  network       = google_compute_network.vpc.id
}

resource "google_compute_firewall" "allow_ssh_http_jenkins" {
  name    = "${var.network_name}-fw"
  network = google_compute_network.vpc.name

  allow {
    protocol = "tcp"
    ports    = ["22", "80", "8080"]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["iac-server"]
}

data "google_compute_image" "ubuntu" {
  family  = "ubuntu-2204-lts"
  project = "ubuntu-os-cloud"
}

resource "google_compute_instance" "vm" {
  name         = var.instance_name
  machine_type = "e2-medium"
  zone         = var.zone

  tags = ["iac-server"]

  metadata = {
    created_by = "terraform"
    ssh-keys   = "ubuntu:${file("~/.ssh/id_rsa.pub")}"
  }

  boot_disk {
    initialize_params {
      image = data.google_compute_image.ubuntu.self_link
      size  = 50
    }
  }

  network_interface {
    network    = google_compute_network.vpc.id
    subnetwork = google_compute_subnetwork.subnet.id

    access_config {}
  }

  service_account {
    scopes = ["https://www.googleapis.com/auth/cloud-platform"]
  }
}

resource "null_resource" "ansible_provisioner" {
  depends_on = [google_compute_instance.vm]

  provisioner "local-exec" {
    command = "cat > inventory.ini << EOF\n[webservers]\n${google_compute_instance.vm.network_interface[0].access_config[0].nat_ip} ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/id_rsa\nEOF\nsleep 60 && ansible-playbook -i inventory.ini ansible/playbooks/docker_jenkins.yml -v"
  }
}

output "vm_external_ip" {
  value       = google_compute_instance.vm.network_interface[0].access_config[0].nat_ip
  description = "External IP of the VM"
}

output "vm_internal_ip" {
  value       = google_compute_instance.vm.network_interface[0].network_ip
  description = "Internal IP of the VM"
}
