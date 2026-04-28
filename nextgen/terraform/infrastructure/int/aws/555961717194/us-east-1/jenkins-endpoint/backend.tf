terraform {
  backend "s3" {
    bucket         = "terraform-state-backend-555961717194.s3-bucket"
    key            = "infrastructure/int/aws/555961717194/us-east-1/jenkins-endpoint"
    region         = "us-east-1"
    dynamodb_table = "imvu-data-analysts-int-us-east-1-tfstate-default-555961717194.dynamodb-table"
  }
}
