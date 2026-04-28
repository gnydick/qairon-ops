### Here we have creation of DataSync Task for moving build-artifacts from 126 account to archival bucket in 126 account.

resource "aws_datasync_task" "artifacts_transition" {
  destination_location_arn = aws_datasync_location_s3.archive_bucket.arn
  name                     = "MoveArtifactsToArchive"
  source_location_arn      = aws_datasync_location_s3.artifacts_bucket.arn
  cloudwatch_log_group_arn = aws_cloudwatch_log_group.datasync_logs.arn


  options {
    gid                            = "NONE"
    log_level                      = "BASIC"
    posix_permissions              = "NONE"
    security_descriptor_copy_flags = "NONE"
    uid                            = "NONE"
    verify_mode                    = "ONLY_FILES_TRANSFERRED"
    bytes_per_second               = -1
  }

}


resource "aws_cloudwatch_log_group" "datasync_logs" {
  name = "/aws/datasync"
}


resource "aws_datasync_location_s3" "artifacts_bucket" {
  s3_bucket_arn = data.terraform_remote_state.hub.outputs.artifact_repo_bucket_arn
  subdirectory  = "/"

  s3_config {
    bucket_access_role_arn = aws_iam_role.artifacts_bucket_role.arn
  }
}


resource "aws_iam_role" "artifacts_bucket_role" {
  name               = "${data.terraform_remote_state.hub.outputs.artifact_repo_bucket_name}DataSyncRole"
  assume_role_policy = <<POLICY
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Principal": {
                "Service": "datasync.amazonaws.com"
            },
            "Action": "sts:AssumeRole",
            "Condition": {
                "StringEquals": {
                    "aws:SourceAccount": "126252960572"
                },
                "ArnLike": {
                    "aws:SourceArn": "arn:aws:datasync:us-west-2:126252960572:*"
                }
            }
        }
    ]
}
POLICY

}
resource "aws_iam_role_policy_attachment" "artifacts_bucket_role_policy_attachment" {
  policy_arn = aws_iam_policy.artifacts_bucket_role_policy.arn
  role       = aws_iam_role.artifacts_bucket_role.name
}

resource "aws_iam_policy" "artifacts_bucket_role_policy" {
  policy = <<POLICY
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Action": [
                "s3:GetBucketLocation",
                "s3:ListBucket",
                "s3:ListBucketMultipartUploads"
            ],
            "Effect": "Allow",
            "Resource": "${data.terraform_remote_state.hub.outputs.artifact_repo_bucket_arn}"
        },
        {
            "Action": [
                "s3:AbortMultipartUpload",
                "s3:DeleteObject",
                "s3:GetObject",
                "s3:ListMultipartUploadParts",
                "s3:PutObjectTagging",
                "s3:GetObjectTagging",
                "s3:PutObject"
            ],
            "Effect": "Allow",
            "Resource": "${data.terraform_remote_state.hub.outputs.artifact_repo_bucket_arn}/*"
        }
    ]
}
POLICY

}


resource "aws_datasync_location_s3" "archive_bucket" {
  s3_bucket_arn = module.archive_bucket.bucket_arn
  subdirectory  = "/s3/126252960572/${data.terraform_remote_state.hub.outputs.artifact_repo_bucket_name}/"

  s3_config {
    bucket_access_role_arn = aws_iam_role.archive_bucket_role.arn
  }
}

resource "aws_iam_role" "archive_bucket_role" {
  name               = "${module.archive_bucket.bucket_name}DataSyncRole"
  assume_role_policy = <<POLICY
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Principal": {
                "Service": "datasync.amazonaws.com"
            },
            "Action": "sts:AssumeRole",
            "Condition": {
                "StringEquals": {
                    "aws:SourceAccount": "126252960572"
                },
                "ArnLike": {
                    "aws:SourceArn": "arn:aws:datasync:us-west-2:126252960572:*"
                }
            }
        }
    ]
}
POLICY

}
resource "aws_iam_role_policy_attachment" "archive_bucket_role_policy_attachment" {
  policy_arn = aws_iam_policy.archive_bucket_role_policy.arn
  role       = aws_iam_role.archive_bucket_role.name
}

resource "aws_iam_policy" "archive_bucket_role_policy" {
  policy = <<POLICY
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Action": [
                "s3:GetBucketLocation",
                "s3:ListBucket",
                "s3:ListBucketMultipartUploads"
            ],
            "Effect": "Allow",
            "Resource": "${module.archive_bucket.bucket_arn}"
        },
        {
            "Action": [
                "s3:AbortMultipartUpload",
                "s3:DeleteObject",
                "s3:GetObject",
                "s3:ListMultipartUploadParts",
                "s3:PutObjectTagging",
                "s3:GetObjectTagging",
                "s3:PutObject"
            ],
            "Effect": "Allow",
            "Resource": "${module.archive_bucket.bucket_arn}/*"
        }
    ]
}
POLICY

}

