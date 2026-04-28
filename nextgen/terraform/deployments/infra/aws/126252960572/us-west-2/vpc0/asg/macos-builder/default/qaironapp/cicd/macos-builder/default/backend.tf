terraform {
  backend "s3" {
    bucket = "terraform-state-backend-126252960572.s3-bucket"
    key = "deployments/infra/aws/126252960572/us-west-2/vpc0/asg/macos-builder/default/qairon/cicd/macos-builder/default"
    region = "us-west-2"
    dynamodb_table = "qairon-engineering-infra-us-west-2-tfstate-default-126252960572.dynamodb-table"
  }
}
