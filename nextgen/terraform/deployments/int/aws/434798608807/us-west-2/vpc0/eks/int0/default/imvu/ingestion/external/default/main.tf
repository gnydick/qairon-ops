module "job-sa" {
  source = "../../../../../../../../../../../../../templates/modules/aws/serviceaccount_role"
  cluster_oidc_provider = data.terraform_remote_state.vpc.outputs.cluster_oidc_providers["vpc0"]["int0"]
  cluster_oidc_provider_arn = data.terraform_remote_state.vpc.outputs.cluster_oidc_provider_arns["vpc0"]["int0"]
  role_name = var.role_name
  sa = format("system:serviceaccount:%s:%s", var.namespace, var.role_name)
}

data "aws_iam_policy_document" "job_policy" {
  # Access EMR configurations
  statement {
    effect = "Allow"
    actions = [
      "s3:ListBucket",
      "s3:GetObject"
    ]
    resources = [
      data.terraform_remote_state.shared-emr.outputs.s3_runtime_bucket_arn,
      format("%s/*",  data.terraform_remote_state.shared-emr.outputs.s3_runtime_bucket_arn)
    ]
  }
  # Access Hive warehouse location
  statement {
    effect = "Allow"
    actions = [
      "s3:ListBucket",
      "s3:GetObject",
      "s3:DeleteObject",
      "s3:PutObject",
      "s3:AbortMultipartUpload",
      "s3:ListMultipartUploadParts"
    ]
    resources = [
      data.terraform_remote_state.shared-emr.outputs.s3_data_bucket_arn,
      format("%s/%s/*", data.terraform_remote_state.shared-emr.outputs.s3_data_bucket_arn, data.terraform_remote_state.metastore0.outputs.central_metastore_dir)
    ]
  }
  # Access Secret Manager
  statement {
    effect    = "Allow"
    actions   = ["SecretsManager:GetSecretValue"]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "iam_policy" {
  policy = data.aws_iam_policy_document.job_policy.json
}

resource "aws_iam_role_policy_attachment" "iam_warehouse_attachment" {
  policy_arn = aws_iam_policy.iam_policy.arn
  role       = module.job-sa.role_name
}