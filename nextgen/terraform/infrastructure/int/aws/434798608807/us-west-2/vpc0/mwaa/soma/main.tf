module "soma_mwaa" {
  source             = "../../../../../../../../templates/modules/aws/mwaa"
  name                  = var.name
  webserver_access_mode = var.webserver_access_mode
  airflow_version = var.airflow_version
  airflow_configuration_options = tomap(local.airflow_cfg)
  environment_class = var.environment_class
  max_workers = var.max_workers
  min_workers = var.min_workers
  schedulers = var.schedulers
  weekly_maintenance_window_start = var.weekly_maintenance_window_start
  subnet_ids = toset([data.terraform_remote_state.vpc.outputs.private_subnet_ids[local.__vpc_name]["mwaa"][0], data.terraform_remote_state.vpc.outputs.private_subnet_ids[local.__vpc_name]["mwaa"][1]])
  additional_security_group_ids = toset([data.terraform_remote_state.vpc.outputs.stack_security_group_ids[local.__vpc_name]["int0"]["nodegroup0"]])
  vpc_id = data.terraform_remote_state.vpc.outputs.vpc_ids[local.__vpc_name]
  account_id = data.aws_caller_identity.core-lib.account_id
  region = var.region
  requirements_local_file = local.mwaa_requirements.file_path
  startup_script_content = templatefile(data.local_file.startup-script.filename, local.mwaa_variables)
  shared_warehouse_bucket_arn = data.terraform_remote_state.shared-emr.outputs.s3_data_bucket_arn
}





resource "aws_s3_object" "kubeconfig" {
  acl                    = "private"
  bucket                 = module.soma_mwaa.bucket_name
  key                    = "dags/kube_config.yaml"
  source                 = "./configs/kube_config.yaml"
}



resource "aws_iam_policy" "jenkins-eks-mwaa-bucket-policy" {
  name = format("%s-mwaa-bucket",data.terraform_remote_state.federationspoke.outputs.xaccount-eks-ci-spoke-role_name)
  policy =<<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": [
        "s3:DeleteObject",
        "s3:GetObject",
        "s3:ListBucket",
        "s3:PutObject"
      ],
      "Effect": "Allow",
      "Resource": [
        "${module.soma_mwaa.bucket_arn}",
        "${module.soma_mwaa.bucket_arn}/dags/*"
      ]
    }
  ]
}
EOF

}

resource "aws_iam_role_policy_attachment" "jenkins-eks-sa-policy-attachment" {
  policy_arn = aws_iam_policy.jenkins-eks-mwaa-bucket-policy.arn
  role = data.terraform_remote_state.federationspoke.outputs.xaccount-eks-ci-spoke-role_name
}
