

variable "azs" {
  type = list(string)
}
variable "tfstate_region" {}
variable "db_parameters_family" {}
variable "db_parameters_group" {
  type = list(
    object({
      name         = string
      value        = string
      apply_method = string
    })
  )
}
variable "allocated_storage" {}
variable "max_allocated_storage" {}
variable "allow_major_version_upgrade" {}
variable "auto_minor_version_upgrade" {}
variable "backup_retention_period" {}
variable "backup_window" {}
variable "copy_tags_to_snapshot" {}
variable "engine" {}
variable "engine_version" {}


variable "delete_automated_backups" {}
variable "deletion_protection" {}
variable "final_snapshot_identifier_prefix" {}
variable "iam_database_authentication_enabled" {}
variable "identifier_prefix" {}
variable "instance_class" {}
variable "name_db_instance" {}
variable "performance_insights_enabled" {}
variable "performance_insights_retention_period" {}
variable "port" {}
variable "publicly_accessible" {}
variable "skip_final_snapshot" {}
variable "storage_type" {}


variable "username" {}
variable "name_prefix" {}

variable "rds_instance_root_username" {}

variable "custom_db_parameter_group" {
  type = bool
}

variable "default_parameter_group" {}
