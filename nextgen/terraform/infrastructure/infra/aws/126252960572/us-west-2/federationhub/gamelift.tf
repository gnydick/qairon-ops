module "xaccount-gamelift-ci" {
  source                    = "../../../../../../templates/modules/aws/sa-iam-role"
  cluster_oidc_provider     = data.terraform_remote_state.vpc.outputs.cluster_oidc_providers["vpc0"]["infra0"]
  cluster_oidc_provider_arn = data.terraform_remote_state.vpc.outputs.cluster_oidc_provider_arns["vpc0"]["infra0"]
  role_name                 = "xaccount-gamelift-ci"
  sa                        = "system:serviceaccount:default:jenkins-gamelift"
}

resource "aws_iam_policy" "assume-spoke-gamelift" {
  name   = "federationhub-gamelift"
  policy = <<EOF
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Action": "sts:AssumeRole",
            "Resource": [
              "arn:aws:iam::132868707156:role/xaccount-gamelift-ci",
              "arn:aws:iam::204012647317:role/xaccount-gamelift-ci",
              "arn:aws:iam::291500716131:role/xaccount-gamelift-ci",
              "arn:aws:iam::407733091588:role/xaccount-gamelift-ci",
              "arn:aws:iam::417738154227:role/xaccount-gamelift-ci",
              "arn:aws:iam::434798608807:role/xaccount-gamelift-ci",
              "arn:aws:iam::661959915760:role/xaccount-gamelift-ci",
              "arn:aws:iam::702861675511:role/xaccount-gamelift-ci",
              "arn:aws:iam::864022835446:role/xaccount-gamelift-ci",
              "arn:aws:iam::923799771136:role/xaccount-gamelift-ci"
            ]
        }
    ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "assume-spoke-gamelift" {
  policy_arn = aws_iam_policy.assume-spoke-gamelift.arn
  role       = module.xaccount-gamelift-ci.role_name
}

resource "aws_iam_policy" "jenkins-sa-gamelift" {
  name   = format("%s.Policy", module.xaccount-gamelift-ci.role_name)
  policy = data.aws_iam_policy_document.jenkins-sa-gamelift.json
}

data "aws_iam_policy_document" "jenkins-sa-gamelift" {

  dynamic "statement" {
    for_each = var.gamelift_account_ids
    content {
      effect  = "Allow"
      actions = [
        "gamelift:CreateAlias",
        "gamelift:CreateBuild",
        "gamelift:CreateFleet",
        "gamelift:DeleteAlias",
        "gamelift:DeleteBuild",
        "gamelift:DeleteFleet",
        "gamelift:DescribeBuild",
        "gamelift:DescribeFleetAttributes",
        "gamelift:ListAliases",
        "gamelift:ListBuilds",
        "gamelift:ListFleets",
        "gamelift:PutScalingPolicy",
        "gamelift:UpdateFleetCapacity"
      ]
      resources = [
        "arn:aws:gamelift:${var.region}:${statement.value}:build/*",
        "arn:aws:gamelift:${var.region}:${statement.value}:fleet/*",
        "arn:aws:gamelift:${var.region}:${statement.value}:alias/*"
      ]
    }
  }

  statement {
    effect  = "Allow"
    actions = [
      "s3:GetObject",
      "s3:ListObject",
      "s3:PutObject"
    ]

    resources = [
      module.artifact_repo.bucket_arn,
      "${module.artifact_repo.bucket_arn}/*"
    ]
  }

  statement {
    effect  = "Allow"
    actions = [
      "iam:PassRole"
    ]
    resources = ["*"]
    condition {
      test     = "StringEquals"
      variable = "iam:PassedToService"
      values   = [
        "gamelift.amazonaws.com"
      ]
    }
  }

}


resource "aws_iam_role_policy_attachment" "jenkins-gl-build-publisher" {
  policy_arn = aws_iam_policy.jenkins-sa-gamelift.arn
  role       = module.xaccount-gamelift-ci.role_name
}

resource "aws_iam_role_policy_attachment" "jenkins-gl-build-ssm-fetcher" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMReadOnlyAccess"
  role       = module.xaccount-gamelift-ci.role_name
}
