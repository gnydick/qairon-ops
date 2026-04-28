module "velero-sa" {
  source                    = "../../../../../../../../../../../../../templates/modules/aws/serviceaccount_role"
  cluster_oidc_provider     = data.terraform_remote_state.vpc.outputs.cluster_oidc_providers["vpc0"]["dev0"]
  cluster_oidc_provider_arn = data.terraform_remote_state.vpc.outputs.cluster_oidc_provider_arns["vpc0"]["dev0"]
  role_name                 = "velero"
  sa                        = "system:serviceaccount:imvu-infra:velero-default"
}

module "velero-backup-bucket" {
  source        = "../../../../../../../../../../../../../templates/modules/aws/uber_s3_no_prefix"
  bucket_prefix = format("%s-velero-backup-bucket", data.aws_caller_identity.core-lib.id)
  tags          = {}
  sse_algorithm = "AES256"
  access_logging = false
  bucket_owner_role = module.velero-sa.role_arn
  kms_arn = ""
  owned = false
  versioning = false
}


## I took permissions from https://aws.amazon.com/ru/blogs/containers/backup-and-restore-your-amazon-eks-cluster-resources-using-velero/
data "aws_iam_policy_document" "velero-perms-doc" {
  statement {
    effect  = "Allow"
    actions = [
      "ec2:DescribeVolumes",
      "ec2:DescribeSnapshots",
      "ec2:CreateTags",
      "ec2:CreateVolume",
      "ec2:CreateSnapshot",
      "ec2:DeleteSnapshot"
    ]
    resources = ["*"]
  }

  statement {
    effect  = "Allow"
    actions = [
      "s3:GetObject",
      "s3:DeleteObject",
      "s3:PutObject",
      "s3:AbortMultipartUpload",
      "s3:ListMultipartUploadParts"
    ]
    resources = ["${module.velero-backup-bucket.bucket_arn}/*"]
  }

  statement {
    effect  = "Allow"
    actions = [
      "s3:ListBucket"
    ]
    resources = [module.velero-backup-bucket.bucket_arn]
  }

}

resource "aws_iam_policy" "velero-perms" {
  policy      = data.aws_iam_policy_document.velero-perms-doc.json
  name_prefix = "velero-perms"
}

resource "aws_iam_role_policy_attachment" "velero-perms-attachment" {
  policy_arn = aws_iam_policy.velero-perms.arn
  role       = module.velero-sa.role_name
}
