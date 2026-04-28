org             = "imvu"
dept            = "de"
environment     = "prod"
role            = "central-metastore"
config          = "default"
region          = "us-west-2"
provider_region = "us-west-2"
tfstate_region  = "us-west-2"



# maximum of 4 each ####
primary_additional_sg_groups   = ["one", "two", "three", "four"]
secondary_additional_sg_groups = ["one", "two", "three", "four"]
########################
master_ebs_configs             = {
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
ec2_autoscaling_role_permissions_boundary = ""
ec2_role_permissions_boundary             = ""
emr_role_permissions_boundary             = ""





auto_termination_idle_timeout = 600


kerberos_config = {
  ad_domain_join_password              = ""
  ad_domain_join_user                  = ""
  cross_realm_trust_principal_password = ""
  kdc_admin_password                   = ""
  realm                                = ""
}
kerberos_enabled = false
