terraform {
  backend "s3" {
    bucket         = "terraform-state-backend-923799771136.s3-bucket"
    key            = "infrastructure/prod/aws/923799771136/us-west-2/jenkins-endpoint"
    region         = "us-west-2"
    dynamodb_table = "qairon-engineering-prod-us-west-2-tfstate-default-923799771136.dynamodb-table"
  }
}
