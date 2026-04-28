resource "google_service_account" "vm_sa" {
  account_id   = "vm-service-account"
  display_name = "Service Account for VM instances"
}
resource "google_project_iam_member" "vm_sa_storage" {
    project = var.project_id
    role    = "roles/storage.objectViewer"
    member  = "serviceAccount:${google_service_account.vm_sa.email}"
}
resource "google_project_iam_member" "vm_sa_sqlclient" {
    project = var.project_id
    role    = "roles/cloudsql.client"
    member  = "serviceAccount:${google_service_account.vm_sa.email}"
  
}
