org             = "qairon"
dept            = "services"
environment     = "infra"
role            = "automation"
config          = "default"
region          = "us-west-2"
provider_region = "us-west-2"


public_subnets = {
  "vpc0" = {
    "eks_nodes" = [],
    "nat_gw"    = ["10.0.0.64/28", "10.0.0.80/28", "10.0.0.96/28", "10.0.0.112/28"],
    "alb"       = ["10.0.8.0/26", "10.0.9.64/26", "10.0.9.128/26", "10.0.9.192/26"],
    "perforce"  = ["10.0.2.144/28", "10.0.2.160/28", "10.0.2.176/28", "10.0.3.192/28"]
  }
}

private_subnets = {
  "vpc0" = {
    "eks_nodes"   = ["10.0.4.0/24", "10.0.5.0/24", "10.0.6.0/24", "10.0.7.0/24"],
    "eks_cp"      = ["10.0.0.0/28", "10.0.0.16/28", "10.0.0.32/28", "10.0.0.48/28"],
    "rds"         = ["10.0.8.64/26", "10.0.8.128/26", "10.0.8.192/26", "10.0.9.0/26"],
    "windows_asg" = ["10.0.0.128/28", "10.0.0.144/28", "10.0.0.160/28", "10.0.0.176/28"],
    "macos_asg"   = ["10.0.1.64/28", "10.0.1.80/28", "10.0.1.96/28", "10.0.1.112/28"],
    "api"         = ["10.0.0.192/28", "10.0.0.208/28", "10.0.0.224/28", "10.0.0.240/28"],
    "nlb"         = ["10.0.1.128/26", "10.0.1.192/26", "10.0.2.0/26", "10.0.2.64/26"],
    "private_alb" = ["10.0.2.192/26", "10.0.3.0/26", "10.0.3.64/26", "10.0.3.128/26"],
    "lambda"      = ["10.0.2.128/28", "10.0.3.208/28", "10.0.3.224/28", "10.0.3.240/28"]
  }
}

subnet_mapping = {
  "nodegroup0" = "eks_nodes"
}


eks_configs = {
  "vpc0" = {
    "infra0" = {
      azs                                  = [],
      cluster_create_timeout               = "90m",
      cluster_delete_timeout               = "90m",
      cluster_egress_cidrs                 = ["0.0.0.0/0"],
      cluster_enabled_log_types            = ["api", "audit", "authenticator", "controllerManager", "scheduler"],
      cluster_endpoint_private_access      = true,
      cluster_endpoint_public_access       = true,
      cluster_endpoint_public_access_cidrs = ["0.0.0.0/0"],
      cluster_log_retention_in_days        = 90,
      cluster_name                         = "infra0",
      eks_version                          = "1.26",
      enable_ebs_csi_driver                = true,
      cni_version                          = "v1.12.6-eksbuild.1",
      kube_proxy_version                   = "v1.26.2-eksbuild.1",
      coredns_version                      = "v1.9.3-eksbuild.2"
    }
  }
}

azs         = ["us-west-2a", "us-west-2b", "us-west-2c", "us-west-2d"]
vpc_configs = {
  "vpc0" = {
    name                 = "vpc0"
    enable_dns_support   = true,
    enable_dns_hostnames = true,
    cidr                 = "10.0.0.0/16"
  }
}

nodegroup_configs = {
  "vpc0" = {
    "infra0" = {
      "nodegroup0" = {
        name                        = "nodegroup0"
        cluster_version             = "1.26"
        custom_ami                  = "ami-05e20e4eb5155ce50"
        node_labels                 = { "tier" : "services" }
        taints                      = []#[{ "key" : "test", "value" : "true", "effect" : "NO_SCHEDULE"}]
        bootstrap_arguments         = "--kube-reserved cpu=250m,memory=1Gi,ephemeral-storage=1Gi --system-reserved cpu=250m,memory=0.2Gi,ephemeral-storage=1Gi  --eviction-hard memory.available<500Mi,nodefs.available<10%"
        key_name                    = "infra-vpc0-infra0"
        associate_public_ip_address = false
        min_size                    = 2
        max_size                    = 16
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
    "eks_nodes"   = { "karpenter.sh/discovery" : "True" },
    "eks_cp"      = {},
    "rds"         = {},
    "windows_asg" = {},
    "macos_asg"   = {},
    "nlb"         = {},
    "perforce"    = {},
    "api"         = {
      "kubernetes.io/role/internal-elb" : "1"
    },
    private_alb = {},
    lambda      = {}
  }
}

tfstate_region     = "us-west-2"
vpc_admin_secrets  = ["datadog_api_key"]
vpc_admin_role_arn = "arn:aws:iam::126252960572:role/aws-reserved/sso.amazonaws.com/us-west-2/AWSReservedSSO_AWSAdministratorAccess_3ee1208d399820e7"
