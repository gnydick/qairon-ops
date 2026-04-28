module "mock-hub-gamelift-ci" {
  source = "../../../../../../templates/modules/aws/sa-iam-role"
  cluster_oidc_provider = data.terraform_remote_state.vpc.outputs.cluster_oidc_providers["vpc0"]["dev0"]
  cluster_oidc_provider_arn = data.terraform_remote_state.vpc.outputs.cluster_oidc_provider_arns["vpc0"]["dev0"]
  role_name = "mock-hub-gamelift-ci"
  sa = "system:serviceaccount:qairon-cicd:jenkins-gamelift"
}


resource "aws_iam_policy" "jenkins-sa-gamelift" {
  name = format("%s.Policy", module.mock-hub-gamelift-ci.role_name)
  policy = data.aws_iam_policy_document.jenkins-sa-gamelift.json
}

data "aws_iam_policy_document" "jenkins-sa-gamelift" {
  statement {
    effect = "Allow"
    actions = [
      "gamelift:*"
    ]
    resources = ["*"]
  }

  statement {
    effect = "Allow"
    actions = [
      "s3:List*",
      "s3:GetObject",
      "s3:PutObject"
    ]

    resources = [
      module.artifact_repo.bucket_arn,
      "${module.artifact_repo.bucket_arn}/*"
    ]
  }

  statement {
    effect = "Allow"
    actions = [
      "iam:PassRole"
    ]
    resources = ["*"]
    condition {
      test = "StringEquals"
      variable = "iam:PassedToService"
      values = [
        "gamelift.amazonaws.com"
      ]
    }
  }
}


resource "aws_iam_role_policy_attachment" "jenkins-gl-build-publisher" {
  policy_arn = aws_iam_policy.jenkins-sa-gamelift.arn
  role = module.mock-hub-gamelift-ci.role_name
}

resource "aws_iam_role_policy_attachment" "jenkins-gl-build-ssm-fetcher" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMReadOnlyAccess"
  role = module.mock-hub-gamelift-ci.role_name
}