org             = "imvu"
dept            = "data-insight"
environment     = "prod"
role            = "infra"
config          = "default"
region          = "us-west-2"
provider_region = "us-west-2"


public_subnets = {
  "vpc0" = {
    "nat_gw" = ["10.13.0.0/28", "10.13.0.16/28", "10.13.0.32/28", "10.13.0.48/28"]
    "alb"    = ["10.13.0.64/26", "10.13.0.128/26", "10.13.0.192/26", "10.13.1.0/26"]
  }
}
private_subnets = {
  "vpc0" = {
    "eks_nodes" = ["10.13.16.0/20", "10.13.32.0/20", "10.13.48.0/20", "10.13.64.0/20"],
    "eks_cp"    = ["10.13.1.64/28", "10.13.1.80/28", "10.13.1.96/28", "10.13.1.112/28"],
    "rds"       = ["10.13.1.128/26", "10.13.1.192/26", "10.13.2.0/26", "10.13.2.64/26"],
    "nlb"       = ["10.13.2.128/26", "10.13.2.192/26", "10.13.3.0/26", "10.13.3.64/26"],
    "vpce"      = ["10.13.3.128/28", "10.13.3.144/28", "10.13.3.160/28", "10.13.3.176/28"],
    "priv_alb"  = ["10.13.3.192/26", "10.13.4.0/26", "10.13.4.64/26", "10.13.4.128/26"],
  }
}


subnet_mapping = {
  "nodegroup0" = "eks_nodes"
}




azs         = ["us-west-2a", "us-west-2b", "us-west-2c", "us-west-2d"]
vpc_configs = {
  "vpc0" = {

    name                 = "vpc0"
    enable_dns_support   = true,
    enable_dns_hostnames = true,
    cidr                 = "10.13.0.0/16"
  }
}


k8s_tags = {
  "vpc0" = {
    "eks_nodes" = { "karpenter.sh/discovery" : "True" },
    "eks_cp"    = {},
    "rds"       = {},
    "nlb"       = {},
    "priv_alb"  = {},
    "vpce"      = {},
    "emr"       = {},
    "priv_alb"  = {},
  }
}


vpc_admin_secrets = [
  "rds_root_password", "es_root_password", "datadog_api_key"
]

