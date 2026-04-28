terraform {
  backend "s3" {
    bucket         = "terraform-state-backend-864022835446.s3-bucket"
    key            = "shared/prod/aws/864022835446/us-west-2/vpc0/s3/streaming_logs"
    region         = "us-west-2"
    dynamodb_table = "imvu-de-prod-us-west-2-tfstate-default-864022835446.dynamodb-table"
  }
}