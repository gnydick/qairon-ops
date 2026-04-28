environment     = "int"
config          = "default"
org             = "imvu"
dept            = "de"
role            = "compute"
region          = "us-west-2"
provider_region = "us-west-2"


public_subnets = {
  "vpc0" = {
    "nat_gw" = ["10.6.0.0/28", "10.6.0.16/28", "10.6.0.32/28", "10.6.0.48/28"],
    "alb"    = ["10.6.0.64/26", "10.6.0.128/26", "10.6.0.192/26", "10.6.1.0/26"],
    "nlb"    = ["10.6.1.64/26", "10.6.1.128/26", "10.6.1.192/26", "10.6.2.0/26"]
  }
}

private_subnets = {
  "vpc0" = {
    "eks_cp"    = ["10.6.5.128/28", "10.6.5.144/28", "10.6.5.160/28", "10.6.5.176/28"],
    "eks_nodes" = ["10.6.80.0/20", "10.6.96.0/20", "10.6.112.0/20", "10.6.128.0/20"],
    "emr"       = ["10.6.16.0/20", "10.6.32.0/20", "10.6.48.0/20", "10.6.64.0/20"],
    "lambda"    = ["10.6.5.192/28", "10.6.5.208/28", "10.6.5.224/28", "10.6.5.240/28"],
    "mwaa"      = ["10.6.144.0/20", "10.6.160.0/20", "10.6.176.0/20", "10.6.192.0/20"],
    "priv_alb"  = ["10.6.4.64/26", "10.6.4.128/26", "10.6.4.192/26", "10.6.5.0/26"],
    "priv_nlb"  = ["10.6.3.64/26", "10.6.3.128/26", "10.6.3.192/26", "10.6.4.0/26"],
    "rds"       = ["10.6.2.64/26", "10.6.2.128/26", "10.6.2.192/26", "10.6.3.0/26"],
    "vpce"      = ["10.6.5.64/28", "10.6.5.80/28", "10.6.5.96/28", "10.6.5.112/28"],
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
    cidr                 = "10.6.0.0/16"
  }
}

nodegroup_configs = {
  "vpc0" = {
    "int0" = {
      "nodegroup0" = {
        name                        = "nodegroup0"
        cluster_version             = "1.27"
        custom_ami                  = "ami-032121bb9a4ea9359"
        node_labels                 = { "tier" : "services" }
        taints                      = []#[{ "key" : "test", "value" : "true", "effect" : "NO_SCHEDULE"}]
        bootstrap_arguments         = "--kube-reserved cpu=250m,memory=1Gi,ephemeral-storage=1Gi --system-reserved cpu=250m,memory=0.2Gi,ephemeral-storage=1Gi  --eviction-hard memory.available<500Mi,nodefs.available<10%"
        key_name                    = "int-434-vpc0-eks-int0"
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
    "eks_nodes"   = { "karpenter.sh/discovery" : "True" },
    "eks_cp"      = {},
    "emr"         = {},
    "rds"         = {},
    "windows_asg" = {},
    "macos_asg"   = {},
    "gluster"     = {},
    "api"         = {
      "kubernetes.io/role/internal-elb" : "1"
    },
    "nlb"           = {},
    "priv_alb"      = {},
    "priv_nlb"      = {},
    "elasticsearch" = {},
    "vpce"          = {},
    "lambda"        = {},
    "mwaa"          = {}
  }
}
vpc_admin_secrets = [
  "rds_root_password", "rds_hive_admin_password", "datadog_api_key"
]
vpc_admin_role_arn = "arn:aws:iam::434798608807:role/aws-reserved/sso.amazonaws.com/us-west-2/AWSReservedSSO_AWSAdministratorAccess_10a4b72f30512591"
additional_control_classes = ["mwaa"]
