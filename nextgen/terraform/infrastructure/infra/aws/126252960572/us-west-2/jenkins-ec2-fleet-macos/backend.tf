terraform {
  backend "s3" {
    bucket         = "terraform-state-backend-126252960572.s3-bucket"
    key            = "infrastructure/infra/aws/126252960572/us-west-2/jenkins-ec2-fleet-macos"
    region         = "us-west-2"
    dynamodb_table = "qairon-engineering-infra-us-west-2-tfstate-default-126252960572.dynamodb-table"
  }
}