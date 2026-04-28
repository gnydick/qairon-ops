terraform {
  backend "s3" {
    bucket         = "terraform-state-backend-555961717194.s3-bucket"
    key            = "infrastructure/int/aws/555961717194/us-east-1/route53"
    region         = "us-east-1"
    dynamodb_table = "di-engineering-int-us-east-1-tfstate-default-555961717194.dynamodb-table"
  }
}