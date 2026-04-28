terraform {
  backend "s3" {
    bucket         = "terraform-state-backend-006643565009.s3-bucket"
    key            = "infrastructure/prod/aws/006643565009/us-west-2/room-recommender"
    region         = "us-west-2"
    dynamodb_table = "imvu-di-prod-us-west-2-tfstate-default-006643565009.dynamodb-table"
  }
}
