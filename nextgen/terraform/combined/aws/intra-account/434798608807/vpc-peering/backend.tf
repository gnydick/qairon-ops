terraform {
  backend "s3" {
    bucket         = "terraform-state-backend-434798608807.s3-bucket"
    key            = "combined/aws/intra-account/434798608807/vpc-peering"
    region         = "us-west-2"
    dynamodb_table = "imvu-de-int-us-west-2-tfstate-default-434798608807.dynamodb-table"
  }
}