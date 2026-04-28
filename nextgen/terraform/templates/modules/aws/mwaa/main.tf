resource "aws_kms_key" "mwaa-kms-key-at-rest" {
  description = "key for at rest data"
  key_usage   = "ENCRYPT_DECRYPT"
  policy      = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "Enable IAM User Permissions",
      "Effect": "Allow",
      "Principal": {
        "AWS": "arn:aws:iam::434798608807:root"
      },
      "Action": "kms:*",
      "Resource": "*"
    },
    {
      "Sid": "Allow logs access",
      "Effect": "Allow",
      "Principal": {
        "Service": "logs.${var.region}.amazonaws.com"
      },
      "Action": [
        "kms:Encrypt*",
        "kms:Decrypt*",
        "kms:ReEncrypt*",
        "kms:GenerateDataKey*",
        "kms:Describe*"
      ],
      "Resource": "*",
      "Condition": {
        "ArnLike": {
          "kms:EncryptionContext:aws:logs:arn": "arn:aws:logs:${var.region}:${var.account_id}:*"
        }
      }
    }
  ]
}
EOF
}

resource "aws_kms_alias" "mwaa-kms-alias" {
  target_key_id = aws_kms_key.mwaa-kms-key-at-rest.id
  name          = format("alias/mwaa-%s", var.name)
}

resource "aws_iam_role" "mwaa-execution" {
  assume_role_policy = data.aws_iam_policy_document.sa-assume-role-policy.json
  name_prefix        = "mwaa-"
}

resource "aws_iam_policy" "iam_warehouse" {
  name_prefix = "tf_shared_warehouse"
  policy = data.aws_iam_policy_document.warehouse.json
}

resource "aws_iam_role_policy_attachment" "iam_warehouse_attachment" {
  policy_arn = aws_iam_policy.iam_warehouse.arn
  role       = aws_iam_role.mwaa-execution.name
}

resource "aws_iam_policy" "exec-role-policy" {
  name_prefix = format("%s-", var.name)
  policy      = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": "airflow:PublishMetrics",
      "Resource": "arn:aws:airflow:${var.region}:${var.account_id}:environment/${var.name}"
    },
    {
      "Effect": "Deny",
      "Action": "s3:ListAllMyBuckets",
      "Resource": [
        "arn:aws:s3:::${module.source_bucket.bucket_name}",
        "arn:aws:s3:::${module.source_bucket.bucket_name}/*"
      ]
    },
    {
      "Effect": "Allow",
      "Action": [
        "s3:GetObject*",
        "s3:GetBucket*",
        "s3:List*"
      ],
      "Resource": [
        "arn:aws:s3:::${module.source_bucket.bucket_name}",
        "arn:aws:s3:::${module.source_bucket.bucket_name}/*"
      ]
    },
    {
      "Effect": "Allow",
      "Action": [
        "logs:CreateLogStream",
        "logs:CreateLogGroup",
        "logs:PutLogEvents",
        "logs:GetLogEvents",
        "logs:GetLogRecord",
        "logs:GetLogGroupFields",
        "logs:GetQueryResults"
      ],
      "Resource": [
        "arn:aws:logs:${var.region}:${var.account_id}:log-group:airflow-${var.name}-*"
      ]
    },
    {
      "Effect": "Allow",
      "Action": [
        "logs:DescribeLogGroups"
      ],
      "Resource": [
        "*"
      ]
    },
    {
      "Effect": "Allow",
      "Action": "cloudwatch:PutMetricData",
      "Resource": "*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "s3:GetAccountPublicAccessBlock"
      ],
      "Resource": "*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "sqs:ChangeMessageVisibility",
        "sqs:DeleteMessage",
        "sqs:GetQueueAttributes",
        "sqs:GetQueueUrl",
        "sqs:ReceiveMessage",
        "sqs:SendMessage"
      ],
      "Resource": "arn:aws:sqs:${var.region}:*:airflow-celery-*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "kms:Decrypt",
        "kms:DescribeKey",
        "kms:GenerateDataKey*",
        "kms:Encrypt"
      ],
      "Resource": "arn:aws:kms:${var.region}:${var.account_id}:key/${aws_kms_key.mwaa-kms-key-at-rest.id}",
      "Condition": {
        "StringLike": {
          "kms:ViaService": [
            "sqs.${var.region}.amazonaws.com",
            "s3.${var.region}.amazonaws.com"
          ]
        }
      }
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "exec-role-pol-attach" {
  policy_arn = aws_iam_policy.exec-role-policy.arn
  role       = aws_iam_role.mwaa-execution.name
}

resource "aws_security_group" "mwaa-sg" {
  name_prefix = var.name
  vpc_id      = var.vpc_id
}

resource "aws_security_group_rule" "mwaa-sg-internal-ingress-additional" {
  for_each                 = var.additional_security_group_ids
  from_port                = 0
  protocol                 = "-1"
  source_security_group_id = each.key
  to_port                  = 0
  type                     = "ingress"
  security_group_id        = aws_security_group.mwaa-sg.id
}


resource "aws_security_group_rule" "mwaa-sg-internal-ingress" {
  from_port                = 0
  protocol                 = "-1"
  security_group_id        = aws_security_group.mwaa-sg.id
  to_port                  = 0
  type                     = "ingress"
  source_security_group_id = aws_security_group.mwaa-sg.id
}


resource "aws_security_group_rule" "mwaa-sg-internal-egress" {
  from_port         = 0
  protocol          = "-1"
  security_group_id = aws_security_group.mwaa-sg.id
  to_port           = 0
  type              = "egress"
  cidr_blocks       = ["0.0.0.0/0"]
}

resource "aws_security_group_rule" "mwaa-sg-internal-egress-additional" {
  for_each                 = var.additional_security_group_ids
  from_port                = 0
  protocol                 = "-1"
  security_group_id        = aws_security_group.mwaa-sg.id
  to_port                  = 0
  type                     = "egress"
  source_security_group_id = each.key
}

module "source_bucket" {
  source            = "../../aws/s3_bucket_no_acl_versioned"
  bucket_prefix     = format("mwaa-source-%s", var.name)
  tags              = {}
  sse_algorithm     = "AES256"
  bucket_owner_role = aws_iam_role.mwaa-execution.arn
  environment = var.environment_class
}

resource "aws_mwaa_environment" "mwaa-env" {
  timeouts {
    create = "30m"
  }

  depends_on = [
    aws_iam_role.mwaa-execution, aws_iam_role_policy_attachment.exec-role-pol-attach,
    aws_iam_role_policy_attachment.iam_warehouse_attachment,
    aws_s3_object.dags, aws_s3_object.reqs, aws_s3_object.startup_script
  ]
  lifecycle {
    create_before_destroy = true
  }
  dag_s3_path                      = "dags/"
  execution_role_arn               = aws_iam_role.mwaa-execution.arn
  name                             = var.name
  source_bucket_arn                = module.source_bucket.bucket_arn
  webserver_access_mode            = var.webserver_access_mode
  airflow_version                  = var.airflow_version
  airflow_configuration_options    = var.airflow_configuration_options
  environment_class                = var.environment_class
  kms_key                          = aws_kms_key.mwaa-kms-key-at-rest.arn
  requirements_s3_path             = "requirements.txt"
  requirements_s3_object_version   = aws_s3_object.reqs.version_id
  startup_script_s3_path           = aws_s3_object.startup_script.key
  startup_script_s3_object_version = aws_s3_object.startup_script.version_id
  logging_configuration {
    dag_processing_logs {
      enabled   = true
      log_level = "WARNING"
    }
    scheduler_logs {
      enabled   = true
      log_level = "WARNING"
    }
    task_logs {
      enabled   = true
      log_level = "WARNING"
    }
    webserver_logs {
      enabled   = true
      log_level = "WARNING"
    }
    worker_logs {
      enabled   = true
      log_level = "WARNING"
    }
  }
  max_workers = var.max_workers
  min_workers = var.min_workers

  schedulers                      = var.schedulers
  weekly_maintenance_window_start = var.weekly_maintenance_window_start

  network_configuration {
    security_group_ids = setunion(var.additional_security_group_ids, toset([aws_security_group.mwaa-sg.id]))
    subnet_ids         = var.subnet_ids
  }

}


resource "aws_s3_object" "reqs" {
  bucket = module.source_bucket.bucket_name
  key    = "requirements.txt"
  source = var.requirements_local_file
}

resource "aws_s3_object" "startup_script" {
  bucket  = module.source_bucket.bucket_name
  key     = "startup.sh"
  content = var.startup_script_content
}

resource "aws_s3_object" "dags" {
  bucket = module.source_bucket.bucket_name
  key    = "dags/"
}
