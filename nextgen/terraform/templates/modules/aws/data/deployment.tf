# qairon id tags
locals {
  base                    = slice(local.paths, length(local.paths)-12, length(local.paths))
  base_key                = join("/", local.base)
  q_deployment_target_key = join("/", local.base)

  q_env                  = var.environment
  q_provider_type        = local.base[1]
  q_provider_native_id   = local.base[2]
  q_provider_id          = join(":", [local.q_env, local.q_provider_type, local.q_provider_native_id])
  q_region               = local.base[3]
  q_region_id            = join(":", [local.q_provider_id, local.q_region])
  q_partition            = local.base[4]
  q_partition_id         = join(":", [local.q_region_id, local.q_partition])
  q_deployment_type      = local.base[5]
  q_deployment_target    = local.base[6]
  q_deployment_target_id = join(":", [
    local.q_partition_id, local.q_deployment_type, local.q_deployment_target
  ])
  q_deployment_target_bin    = local.base[7]
  q_deployment_target_bin_id = join(":", [local.q_deployment_target_id, local.q_deployment_target_bin])
  q_application_id           = local.base[8]
  q_stack                    = local.base[9]
  q_stack_id                 = join(":", [local.q_application_id, local.q_stack])
  q_service                  = local.base[10]
  q_service_id               = join(":", [local.q_stack_id, local.q_service])
  q_deployment_variant       = local.base[11]
  q_deployment_id            = join(":", [
    local.q_deployment_target_bin_id, local.q_service_id, local.q_deployment_variant
  ])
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
    q_deployment_target_bin_id : local.q_deployment_target_bin_id
    q_deployment_target_id : local.q_deployment_target_id
    q_application_id : local.q_application_id
    q_stack : local.q_stack
    q_stack_id : local.q_stack_id
    q_service : local.q_service
    q_service_id : local.q_service_id
    q_deployment_variant : local.q_deployment_variant
    q_deployment_id : local.q_deployment_id
  }


  formatted_tags = [for k, v in local.q_tags : format("%s:%s", k, v)]
  dd_tags        = join("\n", [for tag in local.formatted_tags : "  - ${tag}"])
}
