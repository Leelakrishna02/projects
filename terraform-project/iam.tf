resource "google_service_account" "jenkins" {
  account_id   = "jenkins-sa"
  display_name = "Jenkins Service Account"
}
resource "google_project_iam_member" "jenkins_roles" {
  for_each = toset([
    "roles/viewer",
    "roles/container.admin",
    "roles/compute.admin",
    "roles/storage.admin",
    "roles/iam.serviceAccountUser",
  ])
  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.jenkins.email}"    
}