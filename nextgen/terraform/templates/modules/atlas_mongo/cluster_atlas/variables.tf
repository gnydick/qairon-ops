variable "atlas_public_key" {
  description = "The public API key for MongoDB Atlas"
}
variable "atlas_private_key" {
  description = "The private API key for MongoDB Atlas"
}

variable "atlas_cluster_name" {
  description = "Name of the Atlas cluster"
}

variable "atlas_cluster_type" {
  description = "Type of the Atlas cluster (REPLICASET, SHARDED, GEOSHARDED)"
}

variable "mongo_major_version" {
  description = "Major version of MongoDB cluster"
}

variable "atlas_project_id" {
  description = "ID of the Atlas Project"
}

variable "atlas_num_shards" {
  description = "Quantity of MongoDB shards. Default: 1"
}

variable "atlas_disk_size" {
  description = "Cluster disk size in GB"
}

variable "auto_scaling_disk_enabled" {
  description = "Specifies whether disk auto-scaling is enabled. The default is true.(Boolean)"
}

variable "atlas_instance_type" {
  description = "Atlas Cluster nodes type"
}

variable "atlas_cluster_nodes_count" {
  description = "Quantity of MongoDB nodes in Cluster"
}

variable "atlas_backup_enabled" {
  description = "Enabling backuping.(Boolean)"
}

variable "provider_name" {
  description = "Name of the cloud provider"
}

variable "provider_region_atlas" {
  description = "Provider (AWS) region name. Please take look at: https://docs.atlas.mongodb.com/reference/amazon-aws/"
}

variable "atlas_cluster_priority" {
  description = "Atlas cluster nodes election priority of the region. Default: 7"
}

variable "atlas_read_only_nodes" {
  description = "Number of read-only nodes for Atlas to deploy to the region. Default: 0"
}