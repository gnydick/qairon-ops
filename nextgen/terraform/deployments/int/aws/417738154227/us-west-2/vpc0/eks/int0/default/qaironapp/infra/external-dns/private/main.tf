module "external-dns-sa" {
  source                    = "../../../../../../../../../../../../../templates/modules/aws/serviceaccount_role"
  cluster_oidc_provider     = data.terraform_remote_state.vpc.outputs.cluster_oidc_providers["vpc0"]["int0"]
  cluster_oidc_provider_arn = data.terraform_remote_state.vpc.outputs.cluster_oidc_provider_arns["vpc0"]["int0"]
  role_name                 = "external-dns"
  sa                        = "system:serviceaccount:qairon-infra:external-dns-private"
}

data "aws_iam_policy_document" "external-dns-perms-doc" {
  statement {
    effect  = "Allow"
    actions = [
      "route53:ChangeResourceRecordSets"
    ]
    resources = [
      data.terraform_remote_state.route53.outputs.private_hosted_zone_arn["int.qairon.com"],
      data.terraform_remote_state.route53.outputs.private_hosted_zone_arn["qairondev.qairon.com"],
      data.terraform_remote_state.route53.outputs.private_hosted_zone_arn["qaironqa.qairon.com"]
    ]
  }

  statement {
    effect  = "Allow"
    actions = [
      "route53:ListHostedZones",
      "route53:ListResourceRecordSets"
    ]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "external-dns-perms" {
  policy      = data.aws_iam_policy_document.external-dns-perms-doc.json
  name_prefix = "external-dns-perms"
}

resource "aws_iam_role_policy_attachment" "external-dns-perms-attachment" {

  policy_arn = aws_iam_policy.external-dns-perms.arn
  role       = module.external-dns-sa.role_name
}