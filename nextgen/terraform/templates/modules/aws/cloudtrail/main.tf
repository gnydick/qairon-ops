resource "aws_iam_role" "trail_logger" {
  name = var.trail_name
  assume_role_policy = <<POLICY
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "cloudtrail.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}

POLICY

}
resource "aws_iam_role_policy_attachment" "trailer_role_policy_attachment" {
  policy_arn = aws_iam_policy.trailer_policy.arn
  role = aws_iam_role.trail_logger.name
}

resource "aws_iam_policy" "trailer_policy" {
  policy = <<POLICY
{
  "Version": "2012-10-17",
  "Statement": [
    {

      "Effect": "Allow",
      "Action": [
        "logs:CreateLogStream"
      ],
      "Resource": [
        "arn:aws:logs:${data.aws_region.current.name}:${data.aws_caller_identity.core-lib.id}:log-group:${local
.log_group_name}:log-stream:*"
      ]

    },
    {
      "Effect": "Allow",
      "Action": [
        "logs:PutLogEvents"
      ],
      "Resource": [
        "arn:aws:logs:${data.aws_region.current.name}:${data.aws_caller_identity.core-lib.id}:log-group:${local
.log_group_name}:log-stream:*"
      ]
    }
  ]
}
POLICY

}

locals {
  log_group_name = format("/terraform/cloudtrail/%s", var.trail_name)
}

resource "aws_cloudwatch_log_group" "log_group" {
  name = local.log_group_name
  retention_in_days = 90
  lifecycle {
    create_before_destroy = false
  }


}


resource "aws_cloudtrail" "default" {
  depends_on = [
    aws_cloudwatch_log_group.log_group]
  name = var.trail_name
  enable_logging = var.enable_logging
  s3_bucket_name = var.s3_bucket_name
  enable_log_file_validation = var.enable_log_file_validation
  sns_topic_name = var.sns_topic_name
  is_multi_region_trail = var.is_multi_region_trail
  include_global_service_events = var.include_global_service_events
  cloud_watch_logs_role_arn = aws_iam_role.trail_logger.arn
  cloud_watch_logs_group_arn = "${aws_cloudwatch_log_group.log_group.arn}:*"
  tags = var.extra_tags
  kms_key_id = var.kms_key_arn
  is_organization_trail = var.is_organization_trail
  s3_key_prefix = var.trail_name

  dynamic "event_selector" {
    for_each = var.event_selector
    content {
      include_management_events = lookup(event_selector.value, "include_management_events", null)
      read_write_type = lookup(event_selector.value, "read_write_type", null)

      dynamic "data_resource" {
        for_each = lookup(event_selector.value, "data_resource", [])
        content {
          type = data_resource.value.type
          values = data_resource.value.values
        }
      }
    }
  }
}


resource "aws_athena_workgroup" "primary" {
  name = "primary"
  configuration {

    result_configuration {
      output_location = "s3://${var.s3_bucket_name}/${var.trail_name}/output/"
    }
  }
}


resource "aws_athena_database" "trail_database" {
  depends_on = [aws_athena_workgroup.primary]
  bucket = var.s3_bucket_name
  name = replace(var.trail_name, "/[^[:alnum:]]/", "_")
}

data "template_file" "create_query" {
  template = file("${path.module}/athena_create.sql")
  vars = {
    bucket_name = var.s3_bucket_name
    bucket_url = "${var.s3_bucket_url}/${var.trail_name}/AWSLogs/${data.aws_caller_identity.core-lib.id}/CloudTrail"
    table_name = replace(var.trail_name, "/[^[:alnum:]]/", "_")
  }

}
locals {
  table_name = replace(var.trail_name, "/[^[:alnum:]]/", "_")
}

resource "null_resource" "trail_table" {
  depends_on = [
    module.athena_query_output]
  provisioner "local-exec" {
    command = format("aws athena start-query-execution --query-execution-context 'Database=${aws_athena_database
    .trail_database.name}' --query-string \"%s\" --result-configuration 'OutputLocation=s3://%s/output'", data
    .template_file.create_query.rendered, module.athena_query_output.bucket_name)
  }

}


module "athena_query_output" {
  source = "../../../modules/aws/s3_bucket"
  bucket_prefix = format("%s-athena-output", data.aws_caller_identity.core-lib.id)
  s3_acl = "private"
  tags = {}
}
