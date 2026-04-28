terraform {
  backend "s3" {
    bucket         = "terraform-state-backend-407733091588.s3-bucket"
    key            = "us-west-2/legacy/cicd"
    region         = "us-west-2"
    dynamodb_table = "qairon-engineering-legacy-us-west-2-tfstate-default-407733091588.dynamodb-table"
  }
}
