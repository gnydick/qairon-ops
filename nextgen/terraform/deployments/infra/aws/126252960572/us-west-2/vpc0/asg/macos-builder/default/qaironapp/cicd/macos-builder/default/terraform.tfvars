org = "qairon"
dept = "services"
environment = "infra"
role = "automation"
config = "default"
region = "us-west-2"
provider_region = "us-west-2"
tfstate_region = "us-west-2"
azs = ["us-west-2a", "us-west-2b", "us-west-2c", "us-west-2d"]

availability_zone = "us-west-2a"

builder_name_prefix = "macos-builder"
builders_amount = 0

#TODO: move to separate resource
ami = "ami-005029d9ddc1aec49"
key_name = "infra-vpc0-windows-builders"

secrets = []

#TODO: temporary, should be removed after implementation of the node self-registration
enable_jenkins_node_secrets = true
