terraform {
  backend "s3" {
    bucket = "terraform-state-backend-864022835446.s3-bucket"
    key = "infrastructure/int/aws/864022835446/external/datadog"
    region = "us-west-2"
    dynamodb_table = "imvu-de-prod-us-west-2-tfstate-default-864022835446.dynamodb-table"
  }
}
