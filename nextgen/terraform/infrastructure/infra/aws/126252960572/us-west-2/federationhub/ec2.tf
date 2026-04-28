module "xaccount-ec2-ci" {
  source = "../../../../../../templates/modules/aws/sa-iam-role"
  cluster_oidc_provider = data.terraform_remote_state.vpc.outputs.cluster_oidc_providers["vpc0"]["infra0"]
  cluster_oidc_provider_arn = data.terraform_remote_state.vpc.outputs.cluster_oidc_provider_arns["vpc0"]["infra0"]
  role_name = "xaccount-ec2-ci"
  sa = "system:serviceaccount:default:jenkins-ec2"
  roles_to_trust = ["arn:aws:iam::126252960572:role/xaccount-eks-ci"]
}

resource "aws_iam_policy" "assume-spoke-ec2" {
  name = "federationhub-ec2"
  policy = <<EOF
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Action": "sts:AssumeRole",
            "Resource": [
              "arn:aws:iam::126252960572:role/xaccount-ec2-ci",
              "arn:aws:iam::132868707156:role/xaccount-ec2-ci",
              "arn:aws:iam::204012647317:role/xaccount-ec2-ci",
              "arn:aws:iam::291500716131:role/xaccount-ec2-ci",
              "arn:aws:iam::407733091588:role/xaccount-ec2-ci",
              "arn:aws:iam::417738154227:role/xaccount-ec2-ci",
              "arn:aws:iam::434798608807:role/xaccount-ec2-ci",
              "arn:aws:iam::661959915760:role/xaccount-ec2-ci",
              "arn:aws:iam::702861675511:role/xaccount-ec2-ci",
              "arn:aws:iam::864022835446:role/xaccount-ec2-ci",
              "arn:aws:iam::923799771136:role/xaccount-ec2-ci"
            ]
        }
    ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "assume-spoke-ec2" {
  policy_arn = aws_iam_policy.assume-spoke-ec2.arn
  role = module.xaccount-ec2-ci.role_name
}


resource "aws_iam_policy" "jenkins-sa-ec2" {
  name = format("%s.Policy", module.xaccount-ec2-ci.role_name)
  policy =<<EOF
{
  "Version": "2012-10-17",
  "Statement": [
        {
      "Effect": "Allow",
      "Action": [
        "ec2:*"
      ],
      "Resource": "*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "autoscaling:*"
      ],
      "Resource": "*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "iam:GetInstanceProfile"
      ],
      "Resource": "*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "iam:PassRole"
      ],
      "Resource": "${data.terraform_remote_state.windows_builder.outputs.role_arn}"
    }
  ]
}
EOF

}

resource "aws_iam_role_policy_attachment" "jenkins-sa-ec2-policy-attachment" {
  policy_arn = aws_iam_policy.jenkins-sa-ec2.arn
  role = module.xaccount-ec2-ci.role_name
}
