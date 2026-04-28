provider "aws" {
  region = var.provider_region
  default_tags {
    tags = local.global_tags
  }
}

module "tfstate_s3_bucket" {
  source        = "../../../../../templates/modules/aws/uber_s3_no_prefix"
  bucket_prefix = "terraform-state-backend-555961717194"
  tags = {}
  sse_algorithm = "AES256"
  bucket_owner_role = ""
  kms_arn           = ""
  access_logging = true
  owned          = false
  versioning     = true
}


module "tfstate_dyndb_lock" {
  source           = "../../../../../templates/modules/aws/dynamodb_table"
  billing_mode     = var.billing_mode
  config           = var.config
  environment      = var.environment
  table_prefix     = "${local.regional_prefix}-${data.aws_caller_identity.core-lib.account_id}"
  org              = var.org
  region           = var.region
  stream_enabled   = var.stream_enabled
  stream_view_type = var.stream_view_type
  hash_key         = "LockID"
  hash_key_type    = "S"
  write_capacity   = 0
  dept             = var.dept
  tags             = local.global_tags
  pit_recovery     = true
}
