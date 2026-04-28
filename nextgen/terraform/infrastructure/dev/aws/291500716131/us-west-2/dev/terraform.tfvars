org             = "imvu"
dept            = "di"
environment     = "dev"
role            = "infra"
config          = "default"
region          = "us-west-2"
provider_region = "us-west-2"


public_subnets = {
  "vpc0" = {
    nat_gw = ["10.10.2.192/28", "10.10.2.208/28", "10.10.2.224/28", "10.10.2.240/28"]
    alb    = ["10.10.3.0/28", "10.10.3.16/28", "10.10.3.32/28", "10.10.3.48/28"]
  }
}
private_subnets = {
  "vpc0" = {
    eks_cp      = ["10.10.0.0/28", "10.10.0.16/28", "10.10.0.32/28", "10.10.0.48/28"]
    eks_nodes   = ["10.10.16.0/20", "10.10.32.0/20", "10.10.48.0/20", "10.10.64.0/20"]
    priv_nlb    = ["10.10.0.64/26", "10.10.0.128/26", "10.10.0.192/26", "10.10.1.0/26"]
    priv_alb    = ["10.10.1.64/28", "10.10.1.80/28", "10.10.1.96/28", "10.10.1.112/28"]
    sage_domain = ["10.10.1.128/26", "10.10.1.192/26", "10.10.2.0/26", "10.10.2.64/26"]
    vpce        = ["10.10.2.128/28", "10.10.2.144/28", "10.10.2.160/28", "10.10.2.176/28"]
    rds         = ["10.10.3.64/26", "10.10.3.128/26", "10.10.3.192/26", "10.10.4.0/26"]
    emr         = ["10.10.80.0/20", "10.10.96.0/20", "10.10.112.0/20", "10.10.128.0/20"]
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
    cidr                 = "10.10.0.0/16"
  }
}


k8s_tags = {
  "vpc0" = {
    "eks_cp"      = {}
    "eks_nodes"   = { "karpenter.sh/discovery" : "True" },
    "sage_domain" = {}
    "eks_nodes"   = {},
    "eks_cp"      = {},
    "priv_nlb"    = {},
    "priv_alb"    = {},
    "vpce"        = {},
    "sage_domain" = {},
    "rds"         = {},
    "emr"         = {}
  }
}

vpc_admin_secrets  = ["datadog_api_key", "rds_root_password"]
