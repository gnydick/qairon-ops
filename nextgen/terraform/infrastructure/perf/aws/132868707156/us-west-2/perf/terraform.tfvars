org             = "qairon"
dept            = "services"
environment     = "perf"
role            = "automation"
config          = "default"
region          = "us-west-2"
provider_region = "us-west-2"


public_subnets = {
  "vpc0" = {
    "eks_nodes" = [],
    "nat_gw"    = ["10.4.0.64/28", "10.4.0.80/28", "10.4.0.96/28", "10.4.0.112/28"],
    "alb"       = ["10.4.2.0/26", "10.4.2.64/26", "10.4.2.128/26", "10.4.2.192/26"]
  }
}

private_subnets = {
  "vpc0" = {
    "eks_nodes" = [
      "10.4.4.0/24", "10.4.5.0/24", "10.4.6.0/24", "10.4.7.0/24", "10.4.16.0/20", "10.4.32.0/20", "10.4.48.0/20",
      "10.4.64.0/20"
    ],
    "eks_cp"        = ["10.4.0.0/28", "10.4.0.16/28", "10.4.0.32/28", "10.4.0.48/28"],
    "rds"           = ["10.4.8.64/26", "10.4.8.128/26", "10.4.8.192/26", "10.4.9.0/26"],
    "api"           = ["10.4.0.128/28", "10.4.0.144/28", "10.4.0.160/28", "10.4.0.176/28"],
    "nlb"           = ["10.4.0.192/26", "10.4.1.0/26", "10.4.1.64/26", "10.4.1.128/26"],
    "vpce"          = ["10.4.1.192/28", "10.4.1.208/28", "10.4.1.224/28", "10.4.1.240/28"],
    "priv_alb"      = ["10.4.3.0/26", "10.4.3.64/26", "10.4.3.128/26", "10.4.3.192/26"],
    "lambda"        = ["10.4.8.0/28", "10.4.8.16/28", "10.4.8.32/28", "10.4.8.48/28"],
    "elasticsearch" = ["10.4.9.64/28", "10.4.9.80/28", "10.4.9.96/28", "10.4.9.112/28"]
  }
}

subnet_mapping = {
  "nodegroup0" = "eks_nodes"
}


eks_configs = {
  "vpc0" = {
#    "perf0" = {
#      azs                                  = [],
#      cluster_create_timeout               = "90m",
#      cluster_delete_timeout               = "90m",
#      cluster_egress_cidrs                 = ["0.0.0.0/0"],
#      cluster_enabled_log_types            = ["api", "audit", "authenticator", "controllerManager", "scheduler"],
#      cluster_endpoint_private_access      = true,
#      cluster_endpoint_public_access       = true,
#      cluster_endpoint_public_access_cidrs = ["0.0.0.0/0"],
#      cluster_log_retention_in_days        = 90,
#      cluster_name                         = "perf0",
#      enable_ebs_csi_driver                = true,
#      eks_version                          = "1.26",
#      cni_version                          = "v1.12.6-eksbuild.1",
#      kube_proxy_version                   = "v1.26.2-eksbuild.1",
#      coredns_version                      = "v1.9.3-eksbuild.2"
#    }
  }
}

azs         = ["us-west-2a", "us-west-2b", "us-west-2c", "us-west-2d"]
vpc_configs = {
  "vpc0" = {

    name                 = "vpc0"
    enable_dns_support   = true,
    enable_dns_hostnames = true,
    cidr                 = "10.4.0.0/16"
  }
}

nodegroup_configs = {
  "vpc0" = {
#    "perf0" = {
#      "nodegroup0" = {
#        name                        = "nodegroup0"
#        bootstrap_arguments         = "--node-labels=tier=services,nodegroup=nodegroup0  --kube-reserved cpu=250m,memory=1Gi,ephemeral-storage=1Gi --system-reserved cpu=250m,memory=0.2Gi,ephemeral-storage=1Gi  --eviction-hard memory.available<500Mi,nodefs.available<10%",
#        # Nodelabels,Taints for EKS nodes could be added in bootstrap_arguments
#        key_name                    = "perf-vpc0-perf0",
#        ami                         = "ami-05e20e4eb5155ce50",
#        associate_public_ip_address = false,
#        min_size                    = 0,
#        max_size                    = 16,
#        desired_size                = 0,
#        instance_type               = "m5.xlarge",
#        ebs_size                    = 500,
#        ebs_type                    = "gp3",
#        block_device_name           = "/dev/xvda",
#        monitoring                  = false, # Cloudwatch detailed monitoring
#        reservation_type            = "ON_DEMAND",
#        tags                        = {}
#    }
  }
}

k8s_tags = {
  "vpc0" = {
    "eks_nodes"   = {},
    "eks_cp"      = {},
    "rds"         = {},
    "windows_asg" = {},
    "api"         = {
      "kubernetes.io/role/internal-elb" : "1"
    },
    "nlb"      = {},
    "alb"      = {},
    "vpce"     = {},
    "priv_alb" = {},
    "lambda"   = {},
    "elasticsearch"   = {}
  }
}

vpc_admin_secrets  = ["mongo_qaironperf_password", "mongo_qaironperf_login", "datadog_api_key", "rds_root_password"]
vpc_admin_role_arn = "arn:aws:iam::132868707156:role/aws-reserved/sso.amazonaws.com/us-west-2/AWSReservedSSO_AWSAdministratorAccess_9b5bc724117ec54c"
