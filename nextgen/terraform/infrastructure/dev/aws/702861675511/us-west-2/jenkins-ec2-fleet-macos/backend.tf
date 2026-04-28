terraform {
  backend "s3" {
    bucket         = "terraform-state-backend-702861675511.s3-bucket"
    key            = "infrastructure/dev/aws/702861675511/us-west-2/jenkins-ec2-fleet-macos"
    region         = "us-west-2"
    dynamodb_table = "qairon-engineering-dev-us-west-2-tfstate-default-702861675511.dynamodb-table"
  }
}