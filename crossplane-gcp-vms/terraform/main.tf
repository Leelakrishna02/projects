resource "google_container_cluster" "primary" {
  name     = "crossplane-cluster"
  location = "${var.region}-a"

  remove_default_node_pool = true
  initial_node_count       = 1
}

resource "google_container_node_pool" "primary_nodes" {
  name       = "primary-node-pool"
  location   = "${var.region}-a"
  cluster    = google_container_cluster.primary.name
  node_count = 1

  node_config {
    machine_type = "e2-standard-4"
    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform"
    ]
  }

  lifecycle {
    ignore_changes = [
      node_config[0].resource_labels,
      node_config[0].kubelet_config,
    ]
  }
}

resource "kubernetes_namespace" "crossplane_system" {
  metadata {
    name = "crossplane-system"
  }
  depends_on = [google_container_node_pool.primary_nodes]
}

resource "helm_release" "crossplane" {
  name       = "crossplane"
  repository = "https://charts.crossplane.io/stable"
  chart      = "crossplane"
  namespace  = kubernetes_namespace.crossplane_system.metadata[0].name
  version    = "1.14.0"

  depends_on = [kubernetes_namespace.crossplane_system]
}
