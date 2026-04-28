master_ebs_configs = {
  xda = {
    iops                 = 3000
    size                 = 250
    type                 = "gp3"
    throughput           = 750
    volumes_per_instance = 3
  }
}

core_ebs_configs = {
  xda = {
    iops                 = 3000
    size                 = 250
    type                 = "gp3"
    throughput           = 750
    volumes_per_instance = 3
  }
}

task_ebs_configs = {
  xda = {
    iops                 = 3000
    size                 = 250
    type                 = "gp3"
    throughput           = 750
    volumes_per_instance = 6
  }
}


org             = "imvu"
dept            = "de"
environment     = "prod"
role            = "central-metastore"
config          = "default"
region          = "us-west-2"
provider_region = "us-west-2"
tfstate_region  = "us-west-2"


kerberos_config = {
  ad_domain_join_password              = ""
  ad_domain_join_user                  = ""
  cross_realm_trust_principal_password = ""
  kdc_admin_password                   = ""
  realm                                = ""
}
kerberos_enabled = false

auto_termination_idle_timeout = 600

ec2_autoscaling_role_permissions_boundary = ""
ec2_role_permissions_boundary             = ""
emr_role_permissions_boundary             = ""
steps                                     = []
az_index                                  = 1

private_domain = "prod.de.imvu.gen2.ops.tl."

emr_shared_set = "default"

secret_role_arn = "arn:aws:iam::864022835446:role/AWSReservedSSO_AWSPowerUserAccess_e5257b73f222a5e2"
secrets         = ["shared-hive-user-password"]

