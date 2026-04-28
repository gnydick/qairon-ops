terraform {
  backend "s3" {
    bucket         = "terraform-state-backend-661959915760.s3-bucket"
    key            = "infrastructure/legacy/aws/661959915760/us-west-2/quicksight"
    region         = "us-west-2"
    dynamodb_table = "qairon-engineering-legacy-us-west-2-tfstate-default-661959915760.dynamodb-table"
  }
}
