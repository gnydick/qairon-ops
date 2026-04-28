terraform {
  backend "s3" {
    bucket         = "terraform-state-backend-531586890475.s3-bucket"
    key            = "infrastructure/corp/aws/531586890475/us-west-2/quicksight"
    region         = "us-west-2"
    dynamodb_table = "nydick-it-corp-us-west-2-tfstate-default-531586890475.dynamodb-table"
  }
}
