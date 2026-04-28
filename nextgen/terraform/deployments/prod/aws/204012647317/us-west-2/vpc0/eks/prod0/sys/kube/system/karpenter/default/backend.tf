terraform {
  backend "s3" {
    bucket         = "terraform-state-backend-204012647317.s3-bucket"
    key            = "deployments/prod/aws/204012647317/us-west-2/vpc0/eks/prod0/sys/kube/system/karpenter/default"
    region         = "us-west-2"
    dynamodb_table = "imvu-data-insight-prod-us-west-2-tfstate-default-204012647317.dynamodb-table"
  }
}
