org             = "qairon"
dept            = "services"
environment     = "int"
role            = "automation"
config          = "default"
region          = "us-west-2"
provider_region = "us-west-2"
tfstate_region  = "us-west-2"

orgs = ["qairondev", "qaironqa"]

cust_route_ga_configs = {
  qairondev = {
    ip_address_type = "IPV4"
    from_port       = 10000
    to_port         = 30000

    endpoint_group_from_port = 7777
    endpoint_group_to_port   = 7777
  }
  qaironqa = {
    ip_address_type = "IPV4"
    from_port       = 10000
    to_port         = 30000

    endpoint_group_from_port = 7777
    endpoint_group_to_port   = 7777
  }
}

