resource "google_compute_instance_template" "app_template" {
  name         = "app-instance-template"
  machine_type = "e2-medium"
  region       = var.region

  disk {
    source_image = "projects/debian-cloud/global/images/family/debian-10"
    auto_delete  = true
    boot         = true
  }

  network_interface {
    subnetwork = google_compute_subnetwork.app_subnet.id
    access_config {}
  }

  service_account {
    email  = google_service_account.vm_sa.email
    scopes = ["https://www.googleapis.com/auth/cloud-platform"]
  }
}
resource "google_compute_instance_group_manager" "app_igm" {
  name               = "app-instance-group-manager"
  base_instance_name = "app-instance"
  zone = var.region
  version {
    instance_template = google_compute_instance_template.app_template.id
  }
  target_size        = var.instance_count
}
resource "google_compute_health_check" "http_health" {
  name               = "http-health-check"
  check_interval_sec = 5
  timeout_sec        = 5
  http_health_check {
    port = 80
  }
}
