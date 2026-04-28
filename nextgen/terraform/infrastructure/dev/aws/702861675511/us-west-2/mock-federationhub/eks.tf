module "mock-hub-eks-ci" {
  source                    = "../../../../../../templates/modules/aws/sa-iam-role"
  cluster_oidc_provider     = data.terraform_remote_state.vpc.outputs.cluster_oidc_providers["vpc0"]["dev0"]
  cluster_oidc_provider_arn = data.terraform_remote_state.vpc.outputs.cluster_oidc_provider_arns["vpc0"]["dev0"]
  role_name                 = "mock-hub-eks-ci"
  sa                        = "system:serviceaccount:qairon-cicd:jenkins-default"
}

resource "aws_iam_policy" "mock-hub-perms" {
  name   = "mock-hub-eks"
  policy = <<EOF
{
    "Version": "2012-10-17",
    "Statement": [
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

resource "aws_iam_role_policy_attachment" "mock-hub-perms-eks" {
  policy_arn = aws_iam_policy.mock-hub-perms.arn
  role       = module.mock-hub-eks-ci.role_name
}

resource "aws_secretsmanager_secret" "artifactory-reader" {
  name = "artifactory-reader"
}


resource "aws_iam_policy" "jenkins-eks-sa" {
  name   = format("%s.Policy", module.mock-hub-eks-ci.role_name)
  policy = <<EOF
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
        "arn:aws:s3:::helm-repo-702861675511.s3-bucket",
        "arn:aws:s3:::helm-repo-702861675511.s3-bucket/stable/*"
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
  role       = module.mock-hub-eks-ci.role_name
}

// allow mock-hub-eks-ci iam role to r/o interact with infra account ecr

data "aws_iam_policy_document" "mock-hub-eks-ci-read-infra-policy" {
  statement {
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:BatchGetImage",
      "ecr:DescribeImages",
      "ecr:DescribeRegistry",
      "ecr:DescribeRepositories",
      "ecr:GetAuthorizationToken",
      "ecr:GetDownloadUrlForLayer",
      "ecr:GetLifecyclePolicy",
      "ecr:GetLifecyclePolicyPreview",
      "ecr:GetRegistryPolicy",
      "ecr:GetRepositoryPolicy",
      "ecr:ListImages"
    ]
    effect = "Allow"

    resources = ["arn:aws:ecr:us-west-2:126252960572:repository/*"]
  }
}

resource "aws_iam_policy" "mock-hub-eks-ci-read-infra-policy" {
  policy = data.aws_iam_policy_document.mock-hub-eks-ci-read-infra-policy.json
}

resource "aws_iam_role_policy_attachment" "mock-jenkins-eks-ci-read-infra-policy-attachment" {
  policy_arn = aws_iam_policy.mock-hub-eks-ci-read-infra-policy.arn
  role       = module.mock-hub-eks-ci.role_name
}

module "jenkins-aws-secrets" {
  source   = "../../../../../../templates/modules/aws/sm_secret_tags"
  role_arns = [module.mock-hub-eks-ci.role_arn]
  secrets  = ["jenkins_slack_token", "legacy_jenkins_token", "p4_credentials", "artifactory_user_token"]
  tags     = { "jenkins:credentials:type" = "string" }
}


module "jenkins_windows_user_password" {
  source   = "../../../../../../templates/modules/aws/sm_secret_tags"
  role_arns = [module.mock-hub-eks-ci.role_arn]
  secrets  = var.windows_tagged_secrets
  tags     = {
    "jenkins:credentials:type" : "usernamePassword",
    "jenkins:credentials:username" : "jenkins"
  }
}

module "jenkins_macos_user_password" {
  source   = "../../../../../../templates/modules/aws/sm_secret_tags"
  role_arns = [module.mock-hub-eks-ci.role_arn, data.terraform_remote_state.macos_builder.outputs.role_arn]
  secrets  = var.macos_tagged_secrets
  tags     = {
    "jenkins:credentials:type" : "usernamePassword",
    "jenkins:credentials:username" : "jenkins"
  }
}


resource "aws_iam_role_policy_attachment" "spot-fleet-jenkins-mgmt" {
  policy_arn = aws_iam_policy.jenkins-spot-fleet-mgmt.arn
  role       = module.mock-hub-eks-ci.role_name
}


resource "aws_iam_policy" "jenkins-spot-fleet-mgmt" {
  policy = <<EOF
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