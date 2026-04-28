data "terraform_remote_state" "jenkins-endpoint" {
  backend = "s3"

  config = {
    key = format("second_deployments/%s/aws/%s/%s/vpc0/eks/infra0/default/qairon/cicd/jenkins/default", var.environment, var.account_id, var.region)
    bucket = format("terraform-state-backend-%s.s3-bucket", var.account_id)
    region = var.tfstate_region
  }
}


