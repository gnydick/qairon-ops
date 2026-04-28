data "terraform_remote_state" "shared-emr" {
  backend = "s3"

  config = {
    key    = format("shared/%s/aws/%s/%s/vpc0/emr/default", var.environment, data.aws_caller_identity.core-lib.account_id, var.region)
    bucket = format("terraform-state-backend-%s.s3-bucket", data.aws_caller_identity.core-lib.account_id)
    region = var.tfstate_region
  }
}

