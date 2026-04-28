data "terraform_remote_state" "metastore0" {
  backend = "s3"

  config = {
    key    = format("infrastructure/int/aws/434798608807/us-west-2/vpc0/emr/%s", local.central_metastore)
    bucket = format("terraform-state-backend-%s.s3-bucket", data.aws_caller_identity.core-lib.account_id)
    region = var.tfstate_region
  }
}
