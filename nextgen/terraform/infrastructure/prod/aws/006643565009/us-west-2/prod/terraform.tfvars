environment     = "prod"
config          = "default"
org             = "imvu"
dept            = "di"
role            = "automation"
region          = "us-west-2"
provider_region = "us-west-2"




public_subnets = {
  "vpc0" = {
#    "nat_gw" = ["10.12.0.0/28", "10.12.0.16/28", "10.12.0.32/28", "10.12.0.48/28"],
#    "alb"    = ["10.12.0.128/26", "10.12.0.192/26", "10.12.0.64/26", "10.12.1.0/26"],
#    "nlb"    = ["10.12.1.128/26", "10.12.1.192/26", "10.12.1.64/26", "10.12.2.0/26"]
  }
}

private_subnets = {
  "vpc0" = {
#    "emr"       = ["10.12.16.0/20", "10.12.32.0/20", "10.12.48.0/20", "10.12.64.0/20"],
#    "rds"       = ["10.12.2.128/26", "10.12.2.192/26", "10.12.2.64/26", "10.12.3.0/26"],
#    "priv_nlb"  = ["10.12.3.128/26", "10.12.3.192/26", "10.12.3.64/26", "10.12.4.0/26"],
#    "priv_alb"  = ["10.12.4.128/26", "10.12.4.192/26", "10.12.4.64/26", "10.12.5.0/26"],
#    "vpce"      = ["10.12.5.64/28", "10.12.5.80/28", "10.12.5.96/28", "10.12.5.112/28"],
#    "eks_cp"    = ["10.12.5.128/28", "10.12.5.144/28", "10.12.5.160/28", "10.12.5.176/28"],
#    "eks_nodes" = ["10.12.80.0/20", "10.12.96.0/20", "10.12.112.0/20", "10.12.128.0/20"],

  }
}

subnet_mapping = {
#  "nodegroup0" = "eks_nodes"
}

eks_configs = {
  "vpc0" = {
#    "prod0" = {
#      azs                                  = [],
#      cluster_create_timeout               = "90m",
#      cluster_delete_timeout               = "90m",
#      cluster_egress_cidrs                 = ["0.0.0.0/0"],
#      cluster_enabled_log_types            = ["api", "audit", "authenticator", "controllerManager", "scheduler"],
#      cluster_endpoint_private_access      = true,
#      cluster_endpoint_public_access       = true,
#      cluster_endpoint_public_access_cidrs = ["0.0.0.0/0"],
#      cluster_log_retention_in_days        = 14,
#      cluster_name                         = "prod0",
#      eks_version                          = "1.27",
#      enable_ebs_csi_driver                = true,
#      cni_version                          = "v1.12.6-eksbuild.1",
#      kube_proxy_version                   = "v1.27.1-eksbuild.1",
#      coredns_version                      = "v1.10.1-eksbuild.2"
#    }
  }
}

azs         = ["us-west-2a", "us-west-2b", "us-west-2c", "us-west-2d"]
vpc_configs = {
  "vpc0" = {
    name                 = "vpc0"
    enable_dns_support   = true,
    enable_dns_hostnames = true,
    cidr                 = "10.12.0.0/16"
  }
}

nodegroup_configs = {
  "vpc0" = {

  }
}


k8s_tags = {
  "vpc0" = {
    "eks_nodes" = { "karpenter.sh/discovery" : "True" },
    "eks_cp"    = {},
    "rds"       = {},
    "api"       = {
      "kubernetes.io/role/internal-elb" : "1"
    },
    "nlb"           = {},
    "priv_alb"      = {},
    "elasticsearch" = {},
    "vpce"          = {},
    "emr"           = {},
    "priv_nlb"      = {},
    "priv_alb"      = {},
  }
}

vpc_admin_secrets = [
  "rds_root_password", "datadog_api_key"
]
vpc_admin_role_arn = "arn:aws:iam::006643565009:role/aws-reserved/sso.amazonaws.com/us-west-2/AWSReservedSSO_AWSPowerUserAccess_6e3bc383d84fa4bf"
