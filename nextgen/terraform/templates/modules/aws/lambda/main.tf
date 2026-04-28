resource "aws_iam_role" "iam_for_lambda" {
  name = "iam_for_lambda_${var.name}"

  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Principal": {
        "Service": "lambda.amazonaws.com"
      },
      "Effect": "Allow",
      "Sid": ""
    }
  ]
}
EOF
}

data "aws_iam_policy_document" "lambda_role_policy" {
  # this statement allows in-vpc configuration
  statement {
    actions = [
      "ec2:CreateNetworkInterface",
      "ec2:DescribeNetworkInterfaces",
      "ec2:DeleteNetworkInterface"
    ]
    resources = [
      "*",
    ]
  }

  #this statement allows reading dd_api_key
  statement {
    actions = [
      "secretsmanager:GetSecretValue"
    ]
    resources = [
      data.aws_secretsmanager_secret_version.dd_api_key.arn
    ]
  }
}

data "aws_secretsmanager_secret_version" "dd_api_key" {
  secret_id = var.dd_api_key_secret
}

resource "aws_iam_role_policy" "lambda_vpc_policy" {
  name   = "LambdaVpcPolicy-${var.name}"
  role   = aws_iam_role.iam_for_lambda.id
  policy = data.aws_iam_policy_document.lambda_role_policy.json
}

resource "aws_lambda_function" "lambda_function" {
  filename      = var.archive_path
  function_name = var.name
  role          = aws_iam_role.iam_for_lambda.arn
  handler       = "datadog_lambda.handler.handler"
  memory_size   = var.memory_size
  layers        = [
    "arn:aws:lambda:us-west-2:464622532012:layer:Datadog-Extension:36",
    "arn:aws:lambda:us-west-2:464622532012:layer:Datadog-Python39:67",
    "arn:aws:lambda:us-west-2:126252960572:layer:qcli_1_0_1:4"
  ]
  timeout = var.timeout

  runtime     = var.runtime
  description = var.description

  environment {
    variables = {
      "DD_API_KEY_SECRET_ARN"     = data.aws_secretsmanager_secret_version.dd_api_key.arn
      "DD_CAPTURE_LAMBDA_PAYLOAD" = "true"
      "DD_ENV"                    = var.environment
      "DD_FLUSH_TO_LOG"           = "true"
      "DD_LAMBDA_HANDLER"         = var.handler
      "DD_MERGE_XRAY_TRACES"      = "false"
      "DD_SERVICE"                = "lambda"
      "DD_SITE"                   = "datadoghq.com"
      "DD_TRACE_ENABLED"          = "true"
      "DD_VERSION"                = "1"
      "QAIRON_ENDPOINT"           = "https://qairon.infra.qairon.com"
    }
  }


  dynamic "vpc_config" {
    for_each = var.vpc_config == null ? [] : [var.vpc_config]
    content {
      security_group_ids = vpc_config.value.security_group_ids
      subnet_ids         = vpc_config.value.subnet_ids
    }
  }

  depends_on = [
    aws_cloudwatch_log_group.lambda-log-group,
    aws_iam_role_policy_attachment.lambda_logs
  ]
}

resource "aws_cloudwatch_log_group" "lambda-log-group" {
  name              = "/aws/lambda/${var.name}"
  retention_in_days = 7
}

resource "aws_iam_policy" "lambda_logging" {
  name        = "lambda_logging_${var.name}"
  path        = "/"
  description = "IAM policy for logging from a lambda - ${var.name}"

  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": [
        "logs:CreateLogGroup",
        "logs:CreateLogStream",
        "logs:PutLogEvents"
      ],
      "Resource": "arn:aws:logs:*:*:*",
      "Effect": "Allow"
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "lambda_logs" {
  role       = aws_iam_role.iam_for_lambda.name
  policy_arn = aws_iam_policy.lambda_logging.arn
}