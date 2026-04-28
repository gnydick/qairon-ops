environment     = "prod"
config          = "default"
org             = "imvu"
dept            = "de"
role            = "compute"
region          = "us-west-2"
provider_region = "us-west-2"




public_subnets = {
  "vpc0" = {
    "nat_gw" = ["10.8.0.0/28", "10.8.0.16/28", "10.8.0.32/28", "10.8.0.48/28"],
    "alb"    = ["10.8.0.128/26", "10.8.0.192/26", "10.8.0.64/26", "10.8.1.0/26"],
    "nlb"    = ["10.8.1.128/26", "10.8.1.192/26", "10.8.1.64/26", "10.8.2.0/26"]
  }
}

private_subnets = {
  "vpc0" = {
    "eks_cp"    = ["10.8.5.128/28", "10.8.5.144/28", "10.8.5.160/28", "10.8.5.176/28"],
    "eks_nodes" = ["10.8.80.0/20", "10.8.96.0/20", "10.8.112.0/20", "10.8.128.0/20"],
    "emr"       = ["10.8.16.0/20", "10.8.32.0/20", "10.8.48.0/20", "10.8.64.0/20"],
    "mwaa"      = ["10.8.144.0/20", "10.8.160.0/20", "10.8.176.0/20", "10.8.192.0/20"]
    "priv_alb"  = ["10.8.4.128/26", "10.8.4.192/26", "10.8.4.64/26", "10.8.5.0/26"],
    "priv_nlb"  = ["10.8.3.128/26", "10.8.3.192/26", "10.8.3.64/26", "10.8.4.0/26"],
    "rds"       = ["10.8.2.128/26", "10.8.2.192/26", "10.8.2.64/26", "10.8.3.0/26"],
    "vpce"      = ["10.8.5.64/28", "10.8.5.80/28", "10.8.5.96/28", "10.8.5.112/28"],


  }
}

subnet_mapping = {
  "nodegroup0" = "eks_nodes"
}

eks_configs = {
  "vpc0" = {
    "prod0" = {
      azs                                  = [],
      cluster_create_timeout               = "90m",
      cluster_delete_timeout               = "90m",
      cluster_egress_cidrs                 = ["0.0.0.0/0"],
      cluster_enabled_log_types            = ["api", "audit", "authenticator", "controllerManager", "scheduler"],
      cluster_endpoint_private_access      = true,
      cluster_endpoint_public_access       = true,
      cluster_endpoint_public_access_cidrs = ["0.0.0.0/0"],
      cluster_log_retention_in_days        = 14,
      cluster_name                         = "prod0",
      eks_cp_subnet_name                   = "eks_cp",
      eks_version                          = "1.27",
      enable_ebs_csi_driver                = true,
      cni_version                          = "v1.12.6-eksbuild.1",
      kube_proxy_version                   = "v1.27.1-eksbuild.1",
      coredns_version                      = "v1.10.1-eksbuild.2",
      aws_ebs_csi_driver_version           = "v1.21.0-eksbuild.1"
    }
  }
}

azs         = ["us-west-2a", "us-west-2b", "us-west-2c", "us-west-2d"]
vpc_configs = {
  "vpc0" = {
    name                 = "vpc0"
    enable_dns_support   = true,
    enable_dns_hostnames = true,
    cidr                 = "10.8.0.0/16"
  }
}

nodegroup_configs = {
  "vpc0" = {
    "prod0" = {
      "nodegroup0" = {
        name                        = "nodegroup0"
        cluster_version             = "1.27"
        custom_ami                  = "ami-032121bb9a4ea9359"
        node_labels                 = { "tier" : "services" }
        taints                      = []#[{ "key" : "test", "value" : "true", "effect" : "NO_SCHEDULE"}]
        bootstrap_arguments         = "--kube-reserved cpu=250m,memory=1Gi,ephemeral-storage=1Gi --system-reserved cpu=250m,memory=0.2Gi,ephemeral-storage=1Gi  --eviction-hard memory.available<500Mi,nodefs.available<10%"
        key_name                    = "prod-864-vpc0-ec2"
        associate_public_ip_address = false
        min_size                    = 2
        max_size                    = 4
        desired_size                = 2
        instance_type               = "m6a.large"
        ebs_size                    = 100
        ebs_type                    = "gp3"
        block_device_name           = "/dev/xvda"
        monitoring                  = false # Cloudwatch detailed monitoring
        reservation_type            = "ON_DEMAND" # Could be also "SPOT"
        tags                        = {}
      }
    }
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
    "mwaa"          = {}
  }
}

vpc_admin_secrets = [
  "rds_root_password", "datadog_api_key", "rds_hive_admin_password"
]
vpc_admin_role_arn         = "arn:aws:iam::864022835446:role/aws-reserved/sso.amazonaws.com/us-west-2/AWSReservedSSO_AWSAdministratorAccess_5e1839e54f27bd97"
additional_control_classes = ["mwaa"]
