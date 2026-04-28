data "terraform_remote_state" "room-recommender" {
  backend = "s3"

  config = {
    key    = "infrastructure/prod/aws/204012647317/us-west-2/vpc0/glue/room-recommender"
    bucket = format("terraform-state-backend-%s.s3-bucket", data.aws_caller_identity.core-lib.account_id)
    region = var.tfstate_region
  }
}

