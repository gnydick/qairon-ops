terraform {
  backend "s3" {
    bucket         = "terraform-state-backend-407733091588.s3-bucket"
    key            = "global/route53/hosted_zones"
    region         = "us-west-2"
    dynamodb_table = "qairon-infra-global-us-west-2-tfstate-default-407733091588.dynamodb-table"
  }
}