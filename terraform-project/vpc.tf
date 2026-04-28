resource "google_compute_network" "name" {
  name                    = var.vpc_name
  auto_create_subnetworks = false 
}
resource "google_compute_subnetwork" "subnet" {
  name          = var.subnet_name
  ip_cidr_range = var.subnet_cidr
  network       = google_compute_network.name.id
  region        = var.region
}
resource "google_compute_firewall" "allow_internal" {
  name    = "allow-internal"
  network = google_compute_network.name.id

  allow {
    protocol = "tcp"
    ports    = ["0-65535"]
  }
  source_ranges = [var.internal_cidr]
}
