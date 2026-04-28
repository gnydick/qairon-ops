provider "mongodbatlas" {
  public_key  = var.atlas_public_key
  private_key = var.atlas_private_key
}

resource "mongodbatlas_database_user" "mongodb_user" {
  username           = var.atlas_cluster_username
  password           = var.atlas_cluster_password
  project_id         = var.atlas_project_id
  auth_database_name = var.auth_database_name_atlas

  roles {
    role_name     = "dbAdminAnyDatabase"
    database_name = var.atlas_db_name
  }

  roles {
    role_name     = "readWriteAnyDatabase"
    database_name = var.atlas_db_name
  }

  labels {
    key   = var.atlas_label_key
    value = var.atlas_label_value
  }
}