terraform {
  backend "s3" {
    bucket         = "terraform-state-backend-291500716131.s3-bucket"
    key            = "infrastructure/dev/aws/291500716131/external/datadog"
    region         = "us-west-2"
    dynamodb_table = "imvu-data-insight-dev-us-west-2-tfstate-default-291500716131.dynamodb-table"
  }
}
