locals {
  paths    = split("/", path.cwd)
  base     = slice(local.paths, length(local.paths)-7, length(local.paths))
  base_key = join("/", local.base)
  cur_dir  = slice(local.paths, length(local.paths)-1, length(local.paths)-0)[0]
}

data "aws_caller_identity" "core-lib" {}

data "aws_availability_zones" "available" {
  state = "available"
}

# The AWS region currently being used.
data "aws_region" "current" {
}

# The AWS account id
data "aws_caller_identity" "current" {
}

# The AWS partition (commercial or govcloud)
data "aws_partition" "current" {}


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

  terraform_base_dir = split("/", split("terraform/", path.cwd)[1])[0]

  global_tags = {
    Org              = var.org,
    Dept             = var.dept,
    Environment      = var.environment,
    Role             = var.role,
    Config           = var.config,
    GeneratedBy      = "terraform",
    TerraformBaseDir = local.terraform_base_dir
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

output "account_id" {
  value = data.aws_caller_identity.core-lib.account_id
}
output "caller_arn" {
  value = data.aws_caller_identity.core-lib.arn
}

output "caller_user" {
  value = data.aws_caller_identity.core-lib.user_id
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
