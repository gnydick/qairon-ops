environment     = "prod"
config          = "default"
org             = "imvu"
dept            = "de"
role            = "emr"
region          = "us-west-2"
provider_region = "us-west-2"

tfstate_region = "us-west-2"

allocated_storage           = 128
max_allocated_storage       = 512
allow_major_version_upgrade = false
auto_minor_version_upgrade  = false
backup_retention_period     = 7
backup_window               = "09:00-11:00"
copy_tags_to_snapshot       = false
engine                      = "MySQL"
engine_version              = "5.7.40"
db_parameters_family        = "mysql5.7"
db_parameters_group         = [
  {
    name         = "character_set_client"
    value        = "utf8mb4"
    apply_method = "pending-reboot"
  },
  {
    name         = "character_set_server"
    value        = "utf8mb4"
    apply_method = "pending-reboot"
  },
  {
    name         = "character-set-client-handshake"
    value        = "0"
    apply_method = "pending-reboot"
  },
  {
    name         = "character_set_connection"
    value        = "utf8mb4"
    apply_method = "pending-reboot"
  },
  {
    name         = "character_set_database"
    value        = "utf8mb4"
    apply_method = "pending-reboot"
  },
  {
    name         = "character_set_results"
    value        = "utf8mb4"
    apply_method = "pending-reboot"
  },
  {
    name         = "collation_connection"
    value        = "utf8mb4_bin"
    apply_method = "pending-reboot"
  },
  {
    name         = "collation_server"
    value        = "utf8mb4_bin"
    apply_method = "pending-reboot"
  },
  {
    name         = "skip-character-set-client-handshake"
    value        = "0"
    apply_method = "pending-reboot"
  }
]
delete_automated_backups              = false
deletion_protection                   = false
final_snapshot_identifier_prefix      = "latest"
iam_database_authentication_enabled   = false
identifier_prefix                     = "central-metastore0"
instance_class                        = "db.t3.medium"
name_db_instance                      = "central-metastore0"
performance_insights_enabled          = false
performance_insights_retention_period = 7
port                                  = "3306"
publicly_accessible                   = false
skip_final_snapshot                   = false
storage_type                          = "gp2"
tags                                  = {}
username                              = "emr"


rds_instance_root_username = "root"
default_parameter_group    = ""
multi_az                   = false
subnet_group_name_prefix   = "central-metastore0"

