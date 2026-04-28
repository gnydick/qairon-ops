module "artifact_repo" {
  source        = "../../../../../../templates/modules/aws/s3_bucket_v2"
  bucket_prefix = format("%s-build-input-artifacts", data.aws_caller_identity.core-lib.id)
  s3_acl        = "private"
  sse_algorithm = "AES256"
  tags          = {}
}

resource "aws_s3_bucket_policy" "jenkins-use-build-artifacts" {
  depends_on = [module.artifact_repo]
  bucket     = module.artifact_repo.bucket_name
  policy     = data.aws_iam_policy_document.build-artifact-bucket-policy-doc.json
}

data "aws_iam_role" "administrators" {
  name = "AWSReservedSSO_AWSAdministratorAccess_3ee1208d399820e7"
}

data "aws_iam_role" "artifact-readers" {
  name = "AWSReservedSSO_qaironArtifactReaders_63ae9bba829b2741"
}

data "aws_iam_policy_document" "build-artifact-bucket-policy-doc" {
  source_policy_documents = concat(
    [
      data.aws_iam_policy_document.jenkins-use-build-artifacts-doc.json,
      data.aws_iam_policy_document.artifact-reader-bucket-policy-doc.json,
      data.aws_iam_policy_document.eks-node-role-build-artifacts-doc.json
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
        module.xaccount-eks-ci.role_arn,
        data.aws_iam_role.administrators.arn,
        data.terraform_remote_state.windows_builder.outputs.role_arn,
        data.terraform_remote_state.macos_builder.outputs.role_arn,
        module.xaccount-gamelift-ci.role_arn,
      ]
      type = "AWS"
    }
  }
}

data "aws_iam_policy_document" "eks-node-role-build-artifacts-doc" {
  statement {
    actions   = ["s3:GetObject", "s3:ListBucket", "s3:PutObject"]
    resources = [module.artifact_repo.bucket_arn, "${module.artifact_repo.bucket_arn}/*"]
    principals {
      // allow nodes to use S3 objects inside "docker build"
      identifiers = values(data.terraform_remote_state.vpc.outputs.eks_nodegroup_role_arns["vpc0"]["infra0"])
      type        = "AWS"
    }
  }
}

data "aws_iam_policy_document" "artifact-reader-bucket-policy-doc" {
  statement {
    actions   = ["s3:GetObject", "s3:ListBucket"]
    resources = [module.artifact_repo.bucket_arn, "${module.artifact_repo.bucket_arn}/*"]
    principals {
      identifiers = [
        aws_iam_role.xaccount-s3-ci-spoke.arn,
        data.aws_iam_role.artifact-readers.arn
      ]
      type = "AWS"
    }
  }
}

resource "aws_iam_role_policy_attachment" "s3_read_only_access" {
  for_each   = data.terraform_remote_state.vpc.outputs.eks_nodegroup_role_names["vpc0"]["infra0"]
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
  role       = each.value
}
