org             = "qairon"
dept            = "services"
environment     = "infra"
role            = "automation"
config          = "default"
region          = "us-west-2"
provider_region = "us-west-2"
tfstate_region  = "us-west-2"

fleets = ["macos_builder"]

fleet_configs = {
  macos_builder = {
    ami                    = "ami-0d9c48cc34855039c"
    instance_type          = "mac1.metal"
    key_name               = "infra-vpc0-windows-builders"
    snapshot_id            = ""
    volume_size            = "1000"
    volume_type            = "gp3"
    throughput             = "250"
    instance_profile       = "arn:aws:iam::126252960572:instance-profile/terraform-20220120195644840200000002"
    min_size               = "0"
    max_size               = "3"
    desired                = "1"
    launch_template_in_use = "30"
    vpc_name               = "vpc0"
    subnet_name            = "macos_asg"
    lt_name                = "macos_builder_lt"
    asg_name               = "macos_builder_asg"
    placement_tenancy      = "host"
    resource_group_arn     = "arn:aws:resource-groups:us-west-2:126252960572:group/macos-builder-host-resource-group"
    license_arn            = "arn:aws:license-manager:us-west-2:126252960572:license-configuration:lic-20c2ac61d69a3e57c4c9809929eb76cb"
  }
}