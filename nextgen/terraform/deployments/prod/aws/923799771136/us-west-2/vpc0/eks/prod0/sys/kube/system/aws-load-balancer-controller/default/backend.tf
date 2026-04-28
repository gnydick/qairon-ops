terraform {
  backend "s3" {
    bucket         = "terraform-state-backend-923799771136.s3-bucket"
    key            = "deployments/prod/aws/923799771136/us-west-2/vpc0/eks/prod0/sys/kube/system/aws-load-balancer-controller/default"
    region         = "us-west-2"
    dynamodb_table = "qairon-engineering-prod-us-west-2-tfstate-default-923799771136.dynamodb-table"
  }
}
