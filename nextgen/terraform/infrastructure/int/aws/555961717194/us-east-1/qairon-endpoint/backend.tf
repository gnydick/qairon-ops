terraform {
  backend "s3" {
    bucket         = "terraform-state-backend-555961717194.s3-bucket"
    key            = "infrastructure/int/aws/555961717194/us-east-1/qairon-endpoint"
    region         = "us-east-1"
    dynamodb_table = "imvu-de-int-us-east-1-tfstate-default-555961717194.dynamodb-table"
  }
}
