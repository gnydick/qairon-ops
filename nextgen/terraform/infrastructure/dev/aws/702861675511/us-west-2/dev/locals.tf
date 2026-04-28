locals {
  module_default_tags = local.global_tags
  eks_configs         = {
    "vpc0" = {
      "dev0" = {
        azs                                  = [],
        cluster_create_timeout               = "90m",
        cluster_delete_timeout               = "90m",
        cluster_egress_cidrs                 = ["0.0.0.0/0"],
        cluster_enabled_log_types            = ["api", "audit", "authenticator", "controllerManager", "scheduler"],
        cluster_endpoint_private_access      = true,
        cluster_endpoint_public_access       = true,
        cluster_endpoint_public_access_cidrs = ["0.0.0.0/0"],
        cluster_log_retention_in_days        = 14,
        cluster_name                         = "dev0",
        eks_version                          = "1.26",
        eks_cp_subnet_name                   = "eks_cp",
        enable_ebs_csi_driver                = true,
        cni_version                          = "v1.12.6-eksbuild.1",
        kube_proxy_version                   = "v1.26.2-eksbuild.1",
        coredns_version                      = "v1.9.3-eksbuild.2",
        aws_ebs_csi_driver_version           = "v1.21.0-eksbuild.1",
        tags                                 = local.q_tags
      }
    }
  }
}
