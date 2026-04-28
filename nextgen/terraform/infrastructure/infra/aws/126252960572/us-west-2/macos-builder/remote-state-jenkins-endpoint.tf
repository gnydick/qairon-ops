data "terraform_remote_state" "jenkins-endpoint" {
  backend = "s3"

  config = {
    key = format("deployments/%s/aws/%s/%s/vpc0/eks/infra0/default/qairon/cicd/jenkins/default", var.environment, data.aws_caller_identity.core-lib.account_id, var.region)
    bucket = format("terraform-state-backend-%s.s3-bucket", data.aws_caller_identity.core-lib.account_id)
    region = var.tfstate_region
  }
}


