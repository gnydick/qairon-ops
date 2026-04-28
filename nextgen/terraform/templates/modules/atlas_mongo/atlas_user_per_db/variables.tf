variable "atlas_public_key" {
  description = "The public API key for MongoDB Atlas."
}
variable "atlas_private_key" {
  description = "The private API key for MongoDB Atlas."
}

variable "atlas_project_id" {
  description = "ID of the Atlas Project"
}

variable "atlas_cluster_name" {
  description = "Name of the Atlas cluster."
}

variable "auth_database_name_atlas" {
  description = "Database against which Atlas authenticates the user."
}

variable "atlas_db_name" {
  description = "Name of the database in the cluster."
}

variable "atlas_cluster_username" {
  description = "Username for authenticating to MongoDB."
}

variable "atlas_cluster_password" {
  description = "User's initial password."
}

variable "atlas_scope_type" {
  description = "Type of resource that the user has access to. Valid values are: CLUSTER and DATA_LAKE"
}

variable "atlas_label_key" {
  description = "The lable key"
}

variable "atlas_label_value" {
  description = "The lable value"
}