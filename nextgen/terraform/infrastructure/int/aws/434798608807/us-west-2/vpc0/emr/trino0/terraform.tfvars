


master_ebs_configs = {
    iops                 = 3000
    size                 = 128
    type                 = "gp3"
    throughput           = 750
    volumes_per_instance = 1
}

core_ebs_configs = {
    iops                 = 3000
    size                 = 128
    type                 = "gp3"
    throughput           = 750
    volumes_per_instance = 1
}

task_ebs_configs = {
    iops                 = 3000
    size                 = 128
    type                 = "gp3"
    throughput           = 750
    volumes_per_instance = 1
}


org             = "imvu"
dept            = "de"
environment     = "int"
role            = "spoke-emr"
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






target_protocol = "HTTP"
