org             = "qairon"
dept            = "services"
environment     = "dev"
role            = "automation"
config          = "default"
region          = "us-west-2"
provider_region = "us-west-2"


public_subnets = {
  "vpc0" = {
    "eks_nodes" = [],
    "nat_gw"    = ["10.2.0.64/28", "10.2.0.80/28", "10.2.0.96/28", "10.2.0.112/28"],
    "alb"       = ["10.2.2.64/28", "10.2.2.80/28", "10.2.2.96/28", "10.2.2.112/28"],
    "alb2"      = ["10.2.2.128/28", "10.2.2.144/28", "10.2.2.160/28", "10.2.2.176/28"]
    "fleetiq"   = ["10.2.16.0/20", "10.2.32.0/20", "10.2.48.0/20", "10.2.64.0/20"]
  }
}

private_subnets = {
  "vpc0" = {
    "eks_nodes"     = ["10.2.80.0/20", "10.2.96.0/20", "10.2.112.0/20", "10.2.128.0/20"]
    "eks_cp"        = ["10.2.0.0/28", "10.2.0.16/28", "10.2.0.32/28", "10.2.0.48/28"]
    "rds"           = ["10.2.8.64/26", "10.2.8.128/26", "10.2.8.192/26", "10.2.9.0/26"]
    "windows_asg"   = ["10.2.0.128/28", "10.2.0.144/28", "10.2.0.160/28", "10.2.0.176/28"]
    "macos_asg"     = ["10.2.1.0/28", "10.2.1.16/28", "10.2.1.32/28", "10.2.1.48/28"]
    "api"           = ["10.2.0.192/28", "10.2.0.208/28", "10.2.0.224/28", "10.2.0.240/28"]
    "nlb"           = ["10.2.1.64/26", "10.2.1.128/26", "10.2.1.192/26", "10.2.2.0/26"]
    "elasticsearch" = ["10.2.2.192/28", "10.2.2.208/28", "10.2.2.224/28", "10.2.2.240/28"]
    "priv_alb"      = ["10.2.3.0/28", "10.2.3.16/28", "10.2.3.32/28", "10.2.3.48/28"]
    "vpce"          = ["10.2.3.64/28", "10.2.3.80/28", "10.2.3.96/28", "10.2.3.112/28"]
    "lambda"        = ["10.2.3.128/28", "10.2.3.144/28", "10.2.3.160/28", "10.2.3.176/28"]
  }
}

subnet_mapping = {
  "nodegroup0" = "eks_nodes"
  "jenkins0"   = "eks_nodes"
  "big-iron0"   = "eks_nodes"
}



azs         = ["us-west-2a", "us-west-2b", "us-west-2c", "us-west-2d"]
vpc_configs = {
  "vpc0" = {

    name                 = "vpc0"
    enable_dns_support   = true,
    enable_dns_hostnames = true,
    cidr                 = "10.2.0.0/16"
  }
}

nodegroup_configs = {
  "vpc0" = {
    "dev0" = {
     "nodegroup0" = {
        name                        = "nodegroup0"
        cluster_version             = "1.26"
        custom_ami                  = "ami-05e20e4eb5155ce50"
        node_labels                 = { "tier" : "services" }
        taints                      = []#[{ "key" : "test", "value" : "true", "effect" : "NO_SCHEDULE"}]
        bootstrap_arguments         = "--kube-reserved cpu=250m,memory=1Gi,ephemeral-storage=1Gi --system-reserved cpu=250m,memory=0.2Gi,ephemeral-storage=1Gi  --eviction-hard memory.available<500Mi,nodefs.available<10%"
        key_name                    = "dev-vpc0-dev0"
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
    "rds"         = {},
    "windows_asg" = {},
    "macos_asg"   = {},
    "gluster"     = {},
    "api"         = {
      "kubernetes.io/role/internal-elb" : "1"
    },
    "nlb"           = {},
    "priv_alb"      = {},
    "elasticsearch" = {},
    "vpce"          = {},
    "lambda"        = {}
  }
}

vpc_admin_secrets  = ["rds_root_password", "es_root_password", "cleanspeak_license_id", "datadog_api_key"]
vpc_admin_role_arn = "arn:aws:iam::702861675511:role/aws-reserved/sso.amazonaws.com/us-west-2/AWSReservedSSO_AWSAdministratorAccess_3f59194c025a978c"
additional_control_classes = []
