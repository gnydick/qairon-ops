terraform {
  backend "s3" {
    bucket         = "tf-state-backend-739000507367.s3-bucket"
    key            = "infrastructure/corp/aws/739000507367/us-west-2/quicksight"
    region         = "us-west-2"
    dynamodb_table = "nydick-it-corp-us-west-2-tfstate-default-739000507367.dynamodb-table"
  }
}
