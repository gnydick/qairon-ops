# qairon id tagsdata-eks
locals {
  base                    = slice(var.paths, length(var.paths)-7, length(var.paths))
  base_key                = join("/", var.base)
  q_deployment_target_key = join("/", var.base)


  #  the bin can be dependent on things, set it in each impl
  #  q_deployment_target_bin
  q_env                  = var.environment
  q_provider_type        = var.base[1]
  q_provider_native_id   = var.base[2]
  q_provider_id          = join(":", [local.q_env, local.q_provider_type, local.q_provider_native_id])
  q_region               = var.base[3]
  q_region_id            = join(":", [local.q_provider_id, local.q_region])
  q_base_infra           = var.base[4]
  q_partition            = var.vpc_name
  q_partition_id         = join(":", [local.q_region_id, local.q_partition])
  q_deployment_type      = "eks"
  q_deployment_target    = var.eks_config["cluster_name"]
  q_deployment_target_id = join(":", [local.q_partition, local.q_deployment_type, local.q_deployment_target])

  q_tags = {
    q_env : local.q_env
    q_provider_type : local.q_provider_type
    q_provider_native_id : local.q_provider_native_id
    q_provider_id : local.q_provider_id
    q_region : local.q_region
    q_region_id : local.q_region_id
    q_partition : local.q_partition
    q_partition_id : local.q_partition_id
    q_deployment_type : local.q_deployment_type
    q_deployment_target : local.q_deployment_target
    q_deployment_target_id : local.q_deployment_target_id
  }

  formatted_tags = [for k, v in local.q_tags : format("%s:%s", k, v)]
  dd_tags        = join("\n", [for tag in local.formatted_tags : "  - ${tag}"])
}


