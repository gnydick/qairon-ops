provider "mongodbatlas" {
  public_key  = var.atlas_public_key
  private_key = var.atlas_private_key
}

resource "mongodbatlas_cluster" "mongo_cluster" {
  project_id   = var.atlas_project_id
  name         = var.atlas_cluster_name
  cluster_type = var.atlas_cluster_type
  replication_specs {
    num_shards = var.atlas_num_shards
    regions_config {
      region_name     = var.provider_region_atlas
      electable_nodes = var.atlas_cluster_nodes_count
      priority        = var.atlas_cluster_priority
      read_only_nodes = var.atlas_read_only_nodes
    }
  }
  cloud_backup      = var.atlas_backup_enabled
  auto_scaling_disk_gb_enabled = var.auto_scaling_disk_enabled
  mongo_db_major_version       = var.mongo_major_version

  //Provider Settings "block"
  provider_name               = var.provider_name
  disk_size_gb                = var.atlas_disk_size
  provider_instance_size_name = var.atlas_instance_type
}

resource "mongodbatlas_cloud_backup_schedule" "bck_schedule" {
  project_id   = var.atlas_project_id
  cluster_name = mongodbatlas_cluster.mongo_cluster.name

  reference_hour_of_day    = 8
  reference_minute_of_hour = 10
  restore_window_days      = 5

  policy_item_daily {
    frequency_interval = 1
    retention_unit     = "days"
    retention_value    = 2
  }
}