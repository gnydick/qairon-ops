module "artifact_repo" {
  source        = "../../../../../../templates/modules/aws/s3_bucket"
  bucket_prefix = format("%s-build-input-artifacts", data.aws_caller_identity.core-lib.id)
  s3_acl        = "private"
  tags          = {}
}

resource "aws_s3_bucket_policy" "jenkins-use-build-artifacts" {
  depends_on = [module.artifact_repo]
  bucket     = module.artifact_repo.bucket_name
  policy     = data.aws_iam_policy_document.build-artifact-bucket-policy-doc.json
}

data "aws_iam_role" "administrators" {
  name = "AWSReservedSSO_AWSAdministratorAccess_3f59194c025a978c"
}

data "aws_iam_role" "artifact-readers" {
  name = "AWSReservedSSO_qaironArtifactReaders_5a6bba78082566c5"
}

data "aws_iam_policy_document" "build-artifact-bucket-policy-doc" {
  source_policy_documents = concat(
    [
      data.aws_iam_policy_document.jenkins-use-build-artifacts-doc.json,
      data.aws_iam_policy_document.artifact-reader-bucket-policy-doc.json
    ])
}

// TODO: need to not hard-code that role arn, figure out better way to do it
// TODO: add macos role from remote state
data "aws_iam_policy_document" "jenkins-use-build-artifacts-doc" {
  statement {
    actions   = ["s3:GetObject", "s3:ListBucket", "s3:PutObject"]
    resources = [module.artifact_repo.bucket_arn, "${module.artifact_repo.bucket_arn}/*"]
    principals {
      identifiers = [
        module.mock-hub-eks-ci.role_arn,
        data.aws_iam_role.administrators.arn,
        data.terraform_remote_state.windows_builder.outputs.role_arn,
        module.mock-hub-gamelift-ci.role_arn
      ]
      type = "AWS"
    }
  }
}

data "aws_iam_policy_document" "artifact-reader-bucket-policy-doc" {
  statement {
    actions   = ["s3:GetObject", "s3:ListBucket"]
    resources = [module.artifact_repo.bucket_arn, "${module.artifact_repo.bucket_arn}/*"]
    principals {
      identifiers = [
        data.aws_iam_role.artifact-readers.arn
      ]
      type = "AWS"
    }
  }
}
