terraform {
  backend "s3" {
    bucket         = "terraform-state-backend-864022835446.s3-bucket"
    key            = "terraform/infrastructure/prod/aws/864022835446/us-west-2/data-prod-vpc/emr/security_configurations"
    region         = "us-west-2"
    dynamodb_table = "imvu-de-prod-us-west-2-tfstate-default-864022835446.dynamodb-table"
  }
}
