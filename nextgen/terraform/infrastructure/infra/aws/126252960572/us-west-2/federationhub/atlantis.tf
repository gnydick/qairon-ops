// TODO if this is changed to fargate, this assume role criteria will be different
module "xaccount-atlantis-tf" {
  source                    = "../../../../../../templates/modules/aws/sa-iam-role"
  cluster_oidc_provider     = data.terraform_remote_state.vpc.outputs.cluster_oidc_providers["vpc0"]["infra0"]
  cluster_oidc_provider_arn = data.terraform_remote_state.vpc.outputs.cluster_oidc_provider_arns["vpc0"]["infra0"]
  role_name                 = "xaccount-atlantis-tf"
  sa                        = "system:serviceaccount:default:atlantis"
}

resource "aws_iam_policy" "assume-spoke-atlantis" {
  name   = "federationhub-atlantis"
  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": "sts:AssumeRole",
      "Resource": [
        "arn:aws:iam::132868707156:role/xaccount-atlantis-tf",
        "arn:aws:iam::204012647317:role/xaccount-atlantis-tf",
        "arn:aws:iam::291500716131:role/xaccount-atlantis-tf",
        "arn:aws:iam::407733091588:role/xaccount-atlantis-tf",
        "arn:aws:iam::417738154227:role/xaccount-atlantis-tf",
        "arn:aws:iam::434798608807:role/xaccount-atlantis-tf",
        "arn:aws:iam::661959915760:role/xaccount-atlantis-tf",
        "arn:aws:iam::702861675511:role/xaccount-atlantis-tf",
        "arn:aws:iam::864022835446:role/xaccount-atlantis-tf",
        "arn:aws:iam::923799771136:role/xaccount-atlantis-tf"
      ]
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "assume-spoke-atlantis" {
  policy_arn = aws_iam_policy.assume-spoke-atlantis.arn
  role       = module.xaccount-atlantis-tf.role_name
}

