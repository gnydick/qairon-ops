org             = "qairon"
dept            = "services"
environment     = "dev"
role            = "automation"
config          = "default"
region          = "us-west-2"
provider_region = "us-west-2"
tfstate_region  = "us-west-2"

fleets = ["macos_builder"]

fleet_configs = {
  macos_builder = {
    ami                    = "ami-06f726fd25f0b117a"
    instance_type          = "mac1.metal"
    key_name               = "dev-vpc0-windows-builders"
    snapshot_id            = ""
    volume_size            = "1000"
    volume_type            = "gp3"
    throughput             = "250"
    instance_profile       = "arn:aws:iam::702861675511:instance-profile/terraform-20211025183835112300000003"
    min_size               = "0"
    max_size               = "3"
    desired                = "0"
    launch_template_in_use = "3"
    vpc_name               = "vpc0"
    subnet_name            = "macos_asg"
    lt_name                = "macos_builder_lt"
    asg_name               = "macos_builder_asg"
    placement_tenancy      = "host"
    resource_group_arn     = "arn:aws:resource-groups:us-west-2:702861675511:group/macos-builder-host-resource-group"
    license_arn            = "arn:aws:license-manager:us-west-2:702861675511:license-configuration:lic-40c04cdd7740116cf5e203c93946df50"
  }
}