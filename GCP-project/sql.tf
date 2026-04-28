resource "google_service_networking_connection" "private_vpc_connection" {
  network                 = google_compute_network.my_vpc.id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.private_ip_range.name]
}
resource "google_compute_global_address" "private_ip_alloc" {
  name          = "private-ip-address"
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = 16
  network       = google_compute_network.my_vpc.id 
}
resource "google_sql_user" "app_user" {
  name     = var.db_user
  instance = google_sql_database_instance.app_db_instance.name
  password = var.db_password
}
