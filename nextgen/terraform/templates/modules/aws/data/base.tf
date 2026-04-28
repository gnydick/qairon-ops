# qairon id tags
locals {
  base                    = slice(local.paths, length(local.paths)-5, length(local.paths))
  base_key                = join("/", local.base)



  #  the bin can be dependent on things, set it in each impl
  #  q_deployment_target_bin
  q_env                      = var.environment
  q_provider_type            = local.base[1]
  q_provider_native_id       = local.base[2]
  q_provider_id              = join(":", [local.q_env, local.q_provider_type, local.q_provider_native_id])
  q_region                   = local.base[3]
  q_region_id                = join(":", [local.q_provider_id, local.q_region])



  q_tags = {
    q_env : local.q_env
    q_provider_type : local.q_provider_type
    q_provider_native_id : local.q_provider_native_id
    q_provider_id : local.q_provider_id
    q_region : local.q_region
    q_region_id : local.q_region_id
  }

  formatted_tags = [for k, v in local.q_tags : format("%s: %s", k, v)]
  dd_tags        = join("\n", [for tag in local.formatted_tags : "  - ${tag}"])
}
