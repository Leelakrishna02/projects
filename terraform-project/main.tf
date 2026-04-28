module "vpc" {
  source = "./modules/vpc"

  project_id   = var.project_id
  region       = var.region
  network_name = var.network_name
  subnets = [
    {
      name          = var.subnet_name
      ip_cidr_range = var.subnet_cidr
      region        = var.region
    }
  ]
}
module "gke" {
  source = "./modules/gke"

  project_id   = var.project_id
  region       = var.region
  cluster_name = var.gke_cluster_name
  network_id   = module.vpc.network_id
  subnet_id    = values(module.vpc.subnet_ids)[0]

  depends_on = [module.vpc]
}
module "sql" {
  source = "./modules/sql"

  project_id       = var.project_id
  region           = var.region
  instance_name    = var.db_instance_name
  database_version = var.db_version
  tier             = var.db_tier
  db_name          = var.db_name
  user_name        = var.db_username
  user_password    = var.db_password
  network_id       = module.vpc.network_id

  depends_on = [module.vpc]
}
output "cluster_name" {
  value = module.gke.cluster_name
}

output "cluster_endpoint" {
  value = module.gke.cluster_endpoint
}

output "network_name" {
  value = module.vpc.network_name
}

output "database_instance" {
  value = module.sql.instance_name
}

output "database_connection" {
  value = module.sql.connection_name
}
