terraform {
  backend "s3" {
    bucket         = "terraform-state-backend-132868707156.s3-bucket"
    key            = "infrastructure/perf/aws/132868707156/us-west-2/jenkins-endpoint"
    region         = "us-west-2"
    dynamodb_table = "qairon-engineering-perf-us-west-2-tfstate-default-132868707156.dynamodb-table"
  }
}
