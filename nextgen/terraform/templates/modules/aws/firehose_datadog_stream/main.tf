data "aws_secretsmanager_secret_version" "dd_api_key" {
  secret_id = var.dd_api_key
}


resource "aws_kinesis_firehose_delivery_stream" "delivery_stream" {
  name        = var.name
  destination = "http_endpoint"


  http_endpoint_configuration {
    url                = "https://aws-kinesis-http-intake.logs.datadoghq.com/v1/input"
    name               = "DataDogLambdaStream"
    access_key         = data.aws_secretsmanager_secret_version.dd_api_key.secret_string
    buffering_size     = 4
    buffering_interval = 60
    role_arn           = aws_iam_role.firehose_role.arn
    s3_backup_mode     = "FailedDataOnly"
    retry_duration     = 60

    s3_configuration {
      role_arn           = aws_iam_role.firehose_role.arn
      bucket_arn         = var.failed_records_bucket_arn
      buffering_size        = 5
      buffering_interval    = 300
      prefix             = "eks-control-plane-logs"
      compression_format = "UNCOMPRESSED"
  }

    cloudwatch_logging_options {
      enabled         = true
      log_group_name  = aws_cloudwatch_log_group.firehose_log_group.name
      log_stream_name = aws_cloudwatch_log_stream.firehose_log_stream.name
    }

    request_configuration {
      content_encoding = "GZIP"

      dynamic "common_attributes" {
        for_each = var.tags
        content {
          name  = common_attributes.key
          value = common_attributes.value
        }
      }

    }
  }
}

resource "aws_iam_role" "firehose_role" {
  name = "${var.name}Role"

  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Principal": {
        "Service": "firehose.amazonaws.com"
      },
      "Effect": "Allow",
      "Sid": "",
      "Condition": {
            "StringEquals": {
                "sts:ExternalId": "${var.account_id}"
            }
        }
    }
  ]
}
EOF
}

resource "aws_cloudwatch_log_group" "firehose_log_group" {
  name = "/aws/kinesisfirehose/${var.name}-log-group"
}

resource "aws_cloudwatch_log_stream" "firehose_log_stream" {
  name           = "${var.name}-log-stream"
  log_group_name = aws_cloudwatch_log_group.firehose_log_group.name
}

data "aws_iam_policy_document" "firehose_role_policy_doc" {
  statement {
    actions = [
      "s3:AbortMultipartUpload",
      "s3:GetBucketLocation",
      "s3:GetObject",
      "s3:ListBucket",
      "s3:ListBucketMultipartUploads",
      "s3:PutObject"
    ]
    effect    = "Allow"
    resources = [
      var.failed_records_bucket_arn,
      "${var.failed_records_bucket_arn}/*"
    ]
  }
  statement {
    actions = [
      "logs:PutLogEvents"
    ]
    effect    = "Allow"
    resources = [
      "${aws_cloudwatch_log_stream.firehose_log_stream.arn}:*"
    ]
  }
  statement {
    actions = [
      "kinesis:DescribeStream",
      "kinesis:GetShardIterator",
      "kinesis:GetRecords"
    ]
    effect    = "Allow"
    resources = [
      aws_kinesis_firehose_delivery_stream.delivery_stream.arn
    ]
  }

}

resource "aws_iam_policy" "firehose_role_policy" {
  policy      = data.aws_iam_policy_document.firehose_role_policy_doc.json
  name_prefix = "${var.name}RolePolicy"
}

resource "aws_iam_role_policy_attachment" "firehose_role_policy_attachment" {
  policy_arn = aws_iam_policy.firehose_role_policy.arn
  role       = aws_iam_role.firehose_role.name
}

