module "xaccount-eks-ci" {
  source = "../../../../../../templates/modules/aws/sa-iam-role"
  cluster_oidc_provider = data.terraform_remote_state.vpc.outputs.cluster_oidc_providers["vpc0"]["infra0"]
  cluster_oidc_provider_arn = data.terraform_remote_state.vpc.outputs.cluster_oidc_provider_arns["vpc0"]["infra0"]
  role_name = "xaccount-eks-ci"
  sa = "system:serviceaccount:default:jenkins"
  roles_to_trust = []
}

module "jenkins_windows_user_password" {
  source    = "../../../../../../templates/modules/aws/sm_secret_tags"
  role_arns = [module.xaccount-eks-ci.role_arn]
  secrets   = var.windows_tagged_secrets
  tags      = {
    "jenkins:credentials:type" : "usernamePassword",
    "jenkins:credentials:username" : "jenkins"
  }
}

module "jenkins_macos_user_password" {
  source    = "../../../../../../templates/modules/aws/sm_secret_tags"
  role_arns = [module.xaccount-eks-ci.role_arn, data.terraform_remote_state.packer-instance.outputs.role_arn]
  secrets   = var.macos_tagged_secrets
  tags      = {
    "jenkins:credentials:type" : "usernamePassword",
    "jenkins:credentials:username" : "jenkins"
  }
}

module "jenkins_macos_user_ssh_key" {
  source    = "../../../../../../templates/modules/aws/sm_secret_tags"
  role_arns = [module.xaccount-eks-ci.role_arn]
  secrets   = var.macos_tagged_ssh_key_secrets
  tags      = {
    "jenkins:credentials:type" : "sshUserPrivateKey",
    "jenkins:credentials:username" : "jenkins"
  }
}

resource "aws_iam_policy" "assume-spoke-eks" {
  name = "federationhub-eks"
  policy = <<EOF
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Action": "sts:AssumeRole",
            "Resource": [
              "arn:aws:iam::132868707156:role/xaccount-eks-ci",
              "arn:aws:iam::204012647317:role/xaccount-eks-ci",
              "arn:aws:iam::291500716131:role/xaccount-eks-ci",
              "arn:aws:iam::407733091588:role/xaccount-eks-ci",
              "arn:aws:iam::417738154227:role/xaccount-eks-ci",
              "arn:aws:iam::434798608807:role/xaccount-eks-ci",
              "arn:aws:iam::661959915760:role/xaccount-eks-ci",
              "arn:aws:iam::702861675511:role/xaccount-eks-ci",
              "arn:aws:iam::864022835446:role/xaccount-eks-ci",
              "arn:aws:iam::923799771136:role/xaccount-eks-ci",
              "arn:aws:iam::126252960572:role/xaccount-gamelift-ci",
              "arn:aws:iam::126252960572:role/xaccount-ec2-ci",
              "arn:aws:iam::126252960572:role/xaccount-s3-ci",
              "arn:aws:iam::132868707156:role/xaccount-s3-ci",
              "arn:aws:iam::204012647317:role/xaccount-s3-ci",
              "arn:aws:iam::291500716131:role/xaccount-s3-ci",
              "arn:aws:iam::407733091588:role/xaccount-s3-ci",
              "arn:aws:iam::417738154227:role/xaccount-s3-ci",
              "arn:aws:iam::434798608807:role/xaccount-s3-ci",
              "arn:aws:iam::661959915760:role/xaccount-s3-ci",
              "arn:aws:iam::702861675511:role/xaccount-s3-ci",
              "arn:aws:iam::864022835446:role/xaccount-s3-ci",
              "arn:aws:iam::923799771136:role/xaccount-s3-ci"

            ]
        },
        {
            "Sid": "VisualEditor0",
            "Effect": "Allow",
            "Action": [
                "s3:ListAllMyBuckets",
                "eks:DescribeCluster",
                "eks:ListClusters"
            ],
            "Resource": "*"
        },
        {

            "Effect": "Allow",
            "Action": [
                "secretsmanager:GetSecretValue",
                "secretsmanager:ListSecretVersionIds",
                "secretsmanager:ListSecrets"
            ],
            "Resource": "${aws_secretsmanager_secret.artifactory-reader.arn}"
        },
        {

            "Effect": "Allow",
            "Action": [
                "secretsmanager:ListSecrets",
                "secretsmanager:DescribeSecret"

            ],
            "Resource": "*"
        }

    ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "assume-spoke-eks" {
  policy_arn = aws_iam_policy.assume-spoke-eks.arn
  role = module.xaccount-eks-ci.role_name
}

resource "aws_secretsmanager_secret" "artifactory-reader" {
  name = "artifactory-reader"
}


resource "aws_iam_policy" "jenkins-eks-sa" {
  name = format("%s.Policy", module.xaccount-eks-ci.role_name)
  policy =<<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "Stmt1621879441487",
      "Action": [
        "s3:DeleteObject",
        "s3:GetObject",
        "s3:ListBucket",
        "s3:PutObject"
      ],
      "Effect": "Allow",
      "Resource": [
        "arn:aws:s3:::helm-repo-126252960572.s3-bucket",
        "arn:aws:s3:::helm-repo-126252960572.s3-bucket/stable/*"
      ]
    },
    {
      "Effect": "Allow",
      "Action": [
        "ec2:DescribeSpotFleetInstances",
        "ec2:ModifySpotFleetRequest",
        "ec2:CreateTags",
        "ec2:DescribeRegions",
        "ec2:DescribeInstances",
        "ec2:TerminateInstances",
        "ec2:DescribeInstanceStatus",
        "ec2:DescribeSpotFleetRequests"
      ],
      "Resource": "*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "autoscaling:DescribeAutoScalingGroups",
        "autoscaling:UpdateAutoScalingGroup"
      ],
      "Resource": "*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "iam:ListInstanceProfiles",
        "iam:ListRoles",
        "iam:PassRole"
      ],
      "Resource": "*"
    }
  ]
}
EOF

}

resource "aws_iam_role_policy_attachment" "jenkins-eks-sa-policy-attachment" {
  policy_arn = aws_iam_policy.jenkins-eks-sa.arn
  role = module.xaccount-eks-ci.role_name
}

module "jenkins-aws-secrets" {
  source = "../../../../../../templates/modules/aws/sm_secret_tags"
  role_arns = [module.xaccount-eks-ci.role_arn]
  secrets = ["jenkins_slack_token", "legacy_jenkins_token", "p4_credentials","artifactory_user_token"]
  tags = {"jenkins:credentials:type" = "string"}
}

resource "aws_iam_role_policy_attachment" "spot-fleet-jenkins-mgmt" {
  policy_arn = aws_iam_policy.jenkins-spot-fleet-mgmt.arn
  role       = module.xaccount-eks-ci.role_name
}


resource "aws_iam_policy" "jenkins-spot-fleet-mgmt" {
  policy =<<EOF
{
   "Version":"2012-10-17",
   "Statement":[
      {
         "Effect":"Allow",
         "Action":[
            "ec2:DescribeSpotFleetInstances",
            "ec2:ModifySpotFleetRequest",
            "ec2:CreateTags",
            "ec2:DescribeRegions",
            "ec2:DescribeInstances",
            "ec2:TerminateInstances",
            "ec2:DescribeInstanceStatus",
            "ec2:DescribeSpotFleetRequests"
         ],
         "Resource":"*"
      },
      {
         "Effect":"Allow",
         "Action":[
            "autoscaling:DescribeAutoScalingGroups",
            "autoscaling:UpdateAutoScalingGroup"
         ],
         "Resource":"*"
      },
      {
         "Effect":"Allow",
         "Action":[
            "iam:ListInstanceProfiles",
            "iam:ListRoles",
            "iam:PassRole"
         ],
         "Resource":"*"
      }
   ]
}
EOF
}
