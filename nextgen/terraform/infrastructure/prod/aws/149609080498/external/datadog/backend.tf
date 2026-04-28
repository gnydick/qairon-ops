terraform {
  backend "s3" {
    bucket = "terraform-state-backend-149609080498.s3-bucket"
    key = "infrastructure/prod/aws/149609080498/external/datadog"
    region = "us-east-1"
    dynamodb_table = "imvu-ops-prod-us-east-1-tfstate-default-149609080498.dynamodb-table"
  }
}
