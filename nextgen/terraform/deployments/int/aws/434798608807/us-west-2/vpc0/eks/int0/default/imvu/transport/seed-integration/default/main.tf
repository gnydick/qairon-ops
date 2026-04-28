# Hive Repair role
module "repair-sa" {
  source = "../../../../../../../../../../../../../templates/modules/aws/serviceaccount_role"
  cluster_oidc_provider = data.terraform_remote_state.vpc.outputs.cluster_oidc_providers["vpc0"]["int0"]
  cluster_oidc_provider_arn = data.terraform_remote_state.vpc.outputs.cluster_oidc_provider_arns["vpc0"]["int0"]
  role_name = var.repair_role_name
  sa = format("system:serviceaccount:%s:%s", var.namespace, var.repair_role_name)
}

data "aws_iam_policy_document" "repair_job_policy" {
  # Access EMR configurations
  statement {
    effect = "Allow"
    actions = [
      "s3:ListBucket",
      "s3:GetObject"
    ]
    resources = [
      data.terraform_remote_state.shared-emr.outputs.s3_runtime_bucket_arn,
      format("%s/*", data.terraform_remote_state.shared-emr.outputs.s3_runtime_bucket_arn)
    ]
  }
}

resource "aws_iam_policy" "repair_iam_policy" {
  policy = data.aws_iam_policy_document.repair_job_policy.json
}

resource "aws_iam_role_policy_attachment" "repair_iam_warehouse_attachment" {
  policy_arn = aws_iam_policy.repair_iam_policy.arn
  role       = module.repair-sa.role_name
}


# Data Seed role
module "seed-sa" {
  source = "../../../../../../../../../../../../../templates/modules/aws/serviceaccount_role"
  cluster_oidc_provider = data.terraform_remote_state.vpc.outputs.cluster_oidc_providers["vpc0"]["int0"]
  cluster_oidc_provider_arn = data.terraform_remote_state.vpc.outputs.cluster_oidc_provider_arns["vpc0"]["int0"]
  role_name = var.seed_role_name
  sa = format("system:serviceaccount:%s:%s", var.namespace, var.seed_role_name)
}

data "aws_iam_policy_document" "seed_job_policy" {
  # Access Target Hive warehouse location
  statement {
    effect = "Allow"
    actions = [
      "s3:ListBucket",
      "s3:GetObject",
      "s3:DeleteObject",
      "s3:PutObject",
      "s3:AbortMultipartUpload",
      "s3:ListMultipartUploadParts",
      "s3:ListBucketMultipartUploads"
    ]
    resources = [
      data.terraform_remote_state.shared-emr.outputs.s3_data_bucket_arn,
      format("%s/%s/*", data.terraform_remote_state.shared-emr.outputs.s3_data_bucket_arn, data.terraform_remote_state.metastore0.outputs.central_metastore_dir)
    ]
  }
  # Access Source Hive warehouse location
  statement {
    effect = "Allow"
    actions = [
      "s3:ListBucket",
      "s3:GetObject",
      "s3:AbortMultipartUpload",
      "s3:ListMultipartUploadParts"
    ]
    resources = [
      data.aws_s3_bucket.src_warehouse_bucket.arn,
      format("%s/*", data.aws_s3_bucket.src_warehouse_bucket.arn),
      data.aws_s3_bucket.src_uphold_bucket.arn,
      format("%s/*", data.aws_s3_bucket.src_uphold_bucket.arn),
    ]
  }
}

resource "aws_iam_policy" "seed_iam_policy" {
  policy = data.aws_iam_policy_document.seed_job_policy.json
}

resource "aws_iam_role_policy_attachment" "seed_iam_warehouse_attachment" {
  policy_arn = aws_iam_policy.seed_iam_policy.arn
  role       = module.seed-sa.role_name
}