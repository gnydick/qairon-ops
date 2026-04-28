module "mock-hub-ec2-ci" {
  source = "../../../../../../templates/modules/aws/sa-iam-role"
  cluster_oidc_provider = data.terraform_remote_state.vpc.outputs.cluster_oidc_providers["vpc0"]["dev0"]
  cluster_oidc_provider_arn = data.terraform_remote_state.vpc.outputs.cluster_oidc_provider_arns["vpc0"]["dev0"]
  role_name = "mock-hub-ec2-ci"
  sa = "system:serviceaccount:qairon-cicd:jenkins-ec2"
  roles_to_trust = ["arn:aws:iam::702861675511:role/mock-hub-eks-ci"]
}


resource "aws_iam_policy" "jenkins-sa-ec2" {
  name = format("%s.Policy", module.mock-hub-ec2-ci.role_name)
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
      "Resource": "arn:aws:iam::702861675511:role/windows_builder20211025183832347900000002"
    }
  ]
}
EOF

}

resource "aws_iam_role_policy_attachment" "jenkins-sa-ec2-policy-attachment" {
  policy_arn = aws_iam_policy.jenkins-sa-ec2.arn
  role = module.mock-hub-ec2-ci.role_name
}

