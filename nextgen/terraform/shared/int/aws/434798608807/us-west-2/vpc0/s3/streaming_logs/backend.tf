terraform {
  backend "s3" {
    bucket         = "terraform-state-backend-434798608807.s3-bucket"
    key            = "shared/int/aws/434798608807/us-west-2/vpc0/s3/streaming_logs"
    region         = "us-west-2"
    dynamodb_table = "imvu-de-int-us-west-2-tfstate-default-434798608807.dynamodb-table"
  }
}