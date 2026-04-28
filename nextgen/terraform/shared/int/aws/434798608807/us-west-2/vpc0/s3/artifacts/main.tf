module "artifact_repo" {
  source        = "../../../../../../../../templates/modules/aws/s3_bucket_v3"
#  source        = "../../../../../../../../templates/modules/aws/uber_s3"
  bucket_prefix = format("%s-artifacts", data.aws_caller_identity.core-lib.id)
  s3_acl        = "private"
  sse_algorithm = "AES256"
  tags          = {}
  paths = []
}


resource "aws_s3_bucket_policy" "artifact_repo_policy" {
  depends_on = [module.artifact_repo]
  bucket     = module.artifact_repo.bucket_name
  policy     = data.aws_iam_policy_document.build_artifact_bucket_policy_doc.json
}

data "aws_iam_policy_document" "build_artifact_bucket_policy_doc" {
  source_policy_documents = concat(
    [
      data.aws_iam_policy_document.spoke_role_access_doc.json,
    ])
}

data "aws_iam_policy_document" "spoke_role_access_doc" {
  statement {
    actions   = ["s3:GetObject", "s3:ListBucket", "s3:PutObject"]
    resources = [module.artifact_repo.bucket_arn, "${module.artifact_repo.bucket_arn}/*"]
    principals {
      identifiers = [
        data.terraform_remote_state.federationspoke.outputs.xaccount-eks-ci-spoke-role_arn
      ]
      type = "AWS"
    }
  }
}
