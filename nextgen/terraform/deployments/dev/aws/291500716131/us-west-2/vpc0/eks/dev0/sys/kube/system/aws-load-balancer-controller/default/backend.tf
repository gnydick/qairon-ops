terraform {
  backend "s3" {
    bucket         = "terraform-state-backend-291500716131.s3-bucket"
    key            = "deployments/dev/aws/291500716131/us-west-2/vpc0/eks/dev0/sys/kube/system/aws-load-balancer-controller/default"
    region         = "us-west-2"
    dynamodb_table = "imvu-data-insight-dev-us-west-2-tfstate-default-291500716131.dynamodb-table"
  }
}
