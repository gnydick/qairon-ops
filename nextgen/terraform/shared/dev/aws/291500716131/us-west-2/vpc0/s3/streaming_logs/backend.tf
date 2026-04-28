terraform {
  backend "s3" {
    bucket         = "terraform-state-backend-291500716131.s3-bucket"
    key            = "shared/dev/aws/291500716131/us-west-2/vpc0/s3/streaming_logs"
    region         = "us-west-2"
    dynamodb_table = "imvu-di-dev-us-west-2-tfstate-default-291500716131.dynamodb-table"
  }
}
