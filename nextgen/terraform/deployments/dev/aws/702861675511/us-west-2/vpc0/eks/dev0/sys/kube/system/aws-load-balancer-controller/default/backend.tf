terraform {
  backend "s3" {
    bucket         = "terraform-state-backend-702861675511.s3-bucket"
    key            = "deployments/dev/aws/702861675511/us-west-2/vpc0/eks/dev0/sys/kube/system/aws-load-balancer-controller/default"
    region         = "us-west-2"
    dynamodb_table = "qairon-engineering-dev-us-west-2-tfstate-default-702861675511.dynamodb-table"
  }
}