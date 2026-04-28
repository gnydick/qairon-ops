terraform {
  backend "s3" {
    bucket         = "terraform-state-backend-417738154227.s3-bucket"
    key            = "deployments/int/aws/417738154227/us-west-2/vpc0/eks/int0/sys/kube/system/aws-load-balancer-controller/default"
    region         = "us-west-2"
    dynamodb_table = "qairon-engineering-int-us-west-2-tfstate-default-417738154227.dynamodb-table"
  }
}
