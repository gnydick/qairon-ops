data "aws_iam_roles" "aws-administrator" {
  name_regex  = "AWSReservedSSO_AWSAdministratorAccess_[a-f0-9]*"
  path_prefix = "/aws-reserved/sso.amazonaws.com/"
}

data "aws_ami" "amzlinux-eks-ami-vpc0-prod0" {
  owners      = ["amazon"]
  most_recent = true

  filter {
    name   = "name"
    values = ["amazon-eks-node-${local.eks_versions.vpc0.prod0}-*"]
  }
}

locals {
  eks_versions = {
    "vpc0" = {
      "prod0" = "1.28"
    }
  }

  eks_configs = {
    "vpc0" = {
      "prod0" = {
        cluster_name                         = "prod0",
        cluster_enabled_log_types            = ["api", "audit", "authenticator", "controllerManager", "scheduler"],
        eks_version                          = local.eks_versions.vpc0.prod0
        cluster_endpoint_private_access      = true,
        cluster_endpoint_public_access       = true,
        cluster_endpoint_public_access_cidrs = ["0.0.0.0/0"],
        cluster_create_timeout               = "90m",
        cluster_delete_timeout               = "90m",
        cluster_log_retention_in_days        = 90,
        cluster_egress_cidrs                 = ["0.0.0.0/0"],
        enable_ebs_csi_driver                = true,
        cni_version                          = data.aws_eks_addon_version.vpc-cni-vpc0-prod0.version
        kube_proxy_version                   = data.aws_eks_addon_version.kube-proxy-vpc0-prod0.version
        coredns_version                      = data.aws_eks_addon_version.coredns-vpc0-prod0.version
        aws_ebs_csi_driver_version           = data.aws_eks_addon_version.aws-ebs-csi-driver-vpc0-prod0.version
      }
    }
  }
  nodegroup_configs = {
    "vpc0" = {
      "prod0" = {
        "nodegroup0" = {
          name                        = "nodegroup0"
          cluster_version             = local.eks_versions.vpc0.prod0
          ami                         = data.aws_ami.amzlinux-eks-ami-vpc0-prod0.id
          node_labels                 = { "tier" : "services" }
          taints                      = []#[{ "key" : "test", "value" : "true", "effect" : "NO_SCHEDULE"}]
          bootstrap_arguments         = "--kube-reserved cpu=250m,memory=1Gi,ephemeral-storage=1Gi --system-reserved cpu=250m,memory=0.2Gi,ephemeral-storage=1Gi  --eviction-hard memory.available<500Mi,nodefs.available<10%"
          key_name                    = "prod-204-vpc0-ec2"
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
}

data "aws_eks_addon_version" "vpc-cni-vpc0-prod0" {
  addon_name         = "vpc-cni"
  kubernetes_version = local.eks_versions.vpc0.prod0
}

data "aws_eks_addon_version" "kube-proxy-vpc0-prod0" {
  addon_name         = "kube-proxy"
  kubernetes_version = local.eks_versions.vpc0.prod0
}

data "aws_eks_addon_version" "coredns-vpc0-prod0" {
  addon_name         = "coredns"
  kubernetes_version = local.eks_versions.vpc0.prod0
}

data "aws_eks_addon_version" "aws-ebs-csi-driver-vpc0-prod0" {
  addon_name         = "aws-ebs-csi-driver"
  kubernetes_version = local.eks_versions.vpc0.prod0
}
