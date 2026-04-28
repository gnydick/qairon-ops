module "google_play" {
  source = "../../../../../../templates/modules/aws/sa-iam-role"
  cluster_oidc_provider = data.terraform_remote_state.vpc.outputs.cluster_oidc_providers["vpc0"]["infra0"]
  cluster_oidc_provider_arn = data.terraform_remote_state.vpc.outputs.cluster_oidc_provider_arns["vpc0"]["infra0"]
  role_name = "google-play"
  sa = "system:serviceaccount:default:google-play"
}

module "google-play-secrets" {
  source = "../../../../../../templates/modules/aws/sm_secret"
  role_arn = module.google_play.role_arn
  secrets = ["google-play-service-account-credentials", "imvu-google-play-service-account-credentials"]
}

resource "aws_iam_policy" "jenkins-sa-google-play" {
  name   = format("%s.Policy", module.google_play.role_name)
  policy = data.aws_iam_policy_document.jenkins-sa-google-play.json
}

data "aws_iam_policy_document" "jenkins-sa-google-play" {
  statement {
    effect  = "Allow"
    actions = [
      "s3:GetObject"
    ]

    resources = [
      module.artifact_repo.bucket_arn,
      "${module.artifact_repo.bucket_arn}/*"
    ]
  }
}

resource "aws_iam_role_policy_attachment" "jenkins-sa-google-play" {
  policy_arn = aws_iam_policy.jenkins-sa-google-play.arn
  role       = module.google_play.role_name
}
