resource "google_compute_network" "my_vpc" {
  name                    = var.vpc_name
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "app_subnet" {
    name = "app-subnet"
    ip_cidr_range = "10.0.0.1/24"
    region = var.region
    network = google_compute_network.my_vpc.id
}

resource "google_compute_subnetwork" "db_subnet" {
    name = "db-subnet"
    ip_cidr_range = "10.0.0.2/24"
    region = var.region
    network = google_compute_network.my_vpc.id
    private_ip_google_access = true  
}

resource "google_compute_firewall" "allow_http" {
    name    = "allow-http"
    network = google_compute_network.my_vpc.name

    allow {
        protocol = "tcp"
        ports    = ["80", "443"]
    }

    source_ranges = ["0.0.0.0/0"] 
}

resource "google_compute_firewall" "allow_ssh_from_jenkins" {
    name    = "allow-ssh-from-jenkins"
    network = google_compute_network.my_vpc.name

    allow {
        protocol = "tcp"
        ports    = ["22"]
    }
    source_ranges = ["var.jenkins_cidr"] 
}