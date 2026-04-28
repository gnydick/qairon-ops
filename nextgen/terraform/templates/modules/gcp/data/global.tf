# Info about clients id and email
data "google_client_openid_userinfo" "core-lib" {}

data "google_compute_zones" "available" {
}

# Info about current region,project.
# https://registry.terraform.io/providers/hashicorp/google/latest/docs/data-sources/client_config
data "google_client_config" "current" {}

variable "org" {}
variable "dept" {}
variable "environment" {}
variable "role" {}
variable "config" {}
variable "region" {}
variable "provider_region" {}


locals {

  global_prefix   = "${var.org}-${var.dept}-${var.environment}-${var.role}-${var.config}"
  regional_prefix = "${var.org}-${var.dept}-${var.environment}-${var.region}-${var.role}-${var.config}"
  global_tags = {
    Org         = var.org,
    Dept        = var.dept,
    Environment = var.environment,
    Role        = var.role,
    Config      = var.config,
    GeneratedBy = "terraform"
  }

  global_snake_tags = {
    org          = var.org,
    dept         = var.dept,
    environment  = var.environment,
    role         = var.role,
    config       = var.config,
    generated_by = "terraform"
  }

  regional_tags = merge(
    local.global_tags,
    {
      "Region" = var.region
    }
  )

  regional_snake_tags = merge(
    local.global_snake_tags,
    {
      "region" = var.region
    }
  )

  global_strings = {
    global_prefix   = local.global_prefix,
    regional_prefix = local.regional_prefix
    org             = var.org
    dept            = var.dept
    environment     = var.environment
    role            = var.role
    config          = var.config
    region          = var.region
    provider_region = var.provider_region
  }
  global_maps = {
    global_tags         = local.global_tags,
    global_snake_tags   = local.global_snake_tags,
    regional_tags       = local.regional_tags,
    regional_snake_tags = local.regional_snake_tags
  }
}

output "project" {
  value = data.google_client_config.current.project
}
output "caller_id" {
  value = data.google_client_openid_userinfo.core-lib.id
}

output "caller_email" {
  value = data.google_client_openid_userinfo.core-lib.email
}

output "global_prefix" {
  value = local.global_prefix
}

output "regional_prefix" {
  value = local.regional_prefix
}

output "global_tags" {
  value = local.global_tags
}

output "regional_tags" {
  value = local.regional_tags
}

output "global_strings" {
  value = local.global_strings
}

output "global_maps" {
  value = local.global_maps
}
