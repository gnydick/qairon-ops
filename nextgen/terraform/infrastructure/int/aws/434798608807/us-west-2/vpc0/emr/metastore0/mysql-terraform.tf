provider "mysql" {
  ##
  ## Taken from
  ## nextgen/terraform/second_deployments/int/aws/417738154227/us-west-2/vpc0/eks/int0/qairondev/qairon/services/cleanspeak/default/mysql.tf
  ##
  ## Since RDS is deployed in private network, we use ghost-proxy to reach it from terraform
  ## export POD_NAME=$(kubectl get pods -n automation -l "app.kubernetes.io/name=ghost-proxy,app.kubernetes.io/instance=ghost-proxy-shared-hive-rds" -o jsonpath="{.items[0].metadata.name}")
  ## export CONTAINER_PORT=$(kubectl get pod -n automation $POD_NAME -o jsonpath="{.spec.containers[0].ports[0].containerPort}")
  ## kubectl -n automation port-forward $POD_NAME 3306:$CONTAINER_PORT
  ##
    endpoint = "127.0.0.1:3192"
#  endpoint = data.terraform_remote_state.shared.outputs.db_instance_endpoint[0]
  username = "root"
  password = data.aws_secretsmanager_secret_version.rds_root_password.secret_string
}

data "aws_secretsmanager_secret_version" "rds_root_password" {
  secret_id = data.terraform_remote_state.vpc.outputs.secrets["vpc0"]["rds_root_password"]
}
