resource "aws_iam_role" "iam_for_lambda" {
  name = "iam_for_lambda_${var.name}"

  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Principal": {
        "Service": [
          "lambda.amazonaws.com",
          "edgelambda.amazonaws.com"
        ]
      },
      "Effect": "Allow",
      "Sid": ""
    }
  ]
}
EOF
}

data "aws_iam_policy_document" "lambda_role_policy" {
  # Since lambda@edge will be deployed across many region
  # - we need to create log_groups and upload logs in many regions
  statement {
    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]
    resources = [
      "arn:aws:logs:*:*:*",
    ]
  }

}


resource "aws_iam_role_policy" "lambda_vpc_policy" {
  name   = "Lambda@EdgeLogPolicy${var.name}"
  role   = aws_iam_role.iam_for_lambda.id
  policy = data.aws_iam_policy_document.lambda_role_policy.json
}

resource "aws_lambda_function" "lambda_function" {
  filename      = var.archive_path
  function_name = var.name
  role          = aws_iam_role.iam_for_lambda.arn
  handler       = var.handler
  memory_size   = var.memory_size
  timeout       = var.timeout
  source_code_hash = var.function_hash

  publish = true

  runtime     = var.runtime
  description = var.description
}
