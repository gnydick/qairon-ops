module "liquibase-sa" {
  source                    = "../../../../../../../../../../../../../templates/modules/aws/serviceaccount_role"
  cluster_oidc_provider     = data.terraform_remote_state.vpc.outputs.cluster_oidc_providers["vpc0"]["int0"]
  cluster_oidc_provider_arn = data.terraform_remote_state.vpc.outputs.cluster_oidc_provider_arns["vpc0"]["int0"]
  role_name                 = "liquibase"
  sa                        = var.service_account
}

data "aws_iam_policy_document" "liquibase-emr-permissions" {
  statement {
    effect  = "Allow"
    actions = [
      "elasticmapreduce:ListClusters", "elasticmapreduce:DescribeCluster", "elasticmapreduce:ListInstances"
    ]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "liquibase-emr-permissions" {
  policy      = data.aws_iam_policy_document.liquibase-emr-permissions.json
  name_prefix = "liquibase-emr-permissions"
}

resource "aws_iam_role_policy_attachment" "external-dns-perms-attachment" {
  policy_arn = aws_iam_policy.liquibase-emr-permissions.arn
  role       = module.liquibase-sa.role_name
}


resource "aws_iam_role_policy_attachment" "iam_warehouse_attachment" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
  role       = module.liquibase-sa.role_name
}