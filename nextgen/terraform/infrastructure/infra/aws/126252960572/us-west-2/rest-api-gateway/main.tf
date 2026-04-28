module "rest_api_gateway" {
  source              = "../../../../../../templates/patterns/rest-api-gateway"
  name                = "hook_api_gateway"
  domain_name         = "rest-api.infra.qairon.com"
  atlantis_invoke_arn = module.lambda_atlantis_master.invoke_arn
  jenkins_invoke_arn  = module.lambda_jenkins_redirect.invoke_arn
  zone_id             = data.terraform_remote_state.route53.outputs.public_hosted_zone_id
  bitbucket_cidrs     = concat(local.bitbucket_pipelines_cidrs, local.bitbucket_webhook_cidrs, local.additional_addresses)
}

data "archive_file" "python_lambda_package" {
  type        = "zip"
  source_file = "${path.module}/lambda_function.py"
  output_path = "${path.module}/function.zip"
}

module "lambda_jenkins_redirect" {
  source       = "../../../../../../templates/modules/aws/lambda"
  name         = "jenkins_redirect"
  archive_path = data.archive_file.python_lambda_package.output_path
  handler      = "lambda_function.lambda_handler"
  runtime      = "python3.9"
  timeout      = 10
  description  = "Function which process requests from rest api gateway and redirects them to private jenkins instance"
  memory_size  = 128
  vpc_config   = {
    subnet_ids         = data.terraform_remote_state.vpc.outputs.private_subnet_ids["vpc0"]["lambda"]
    security_group_ids = [aws_security_group.lambda-bb-hook-sg.id]
  }
  dd_api_key_secret = data.terraform_remote_state.vpc.outputs.secrets["vpc0"]["datadog_api_key"]
  environment       = var.environment
}

module "lambda_atlantis_master" {
  source       = "../../../../../../templates/modules/aws/lambda"
  name         = "atlantis_trigger_master"
  archive_path = data.archive_file.python_lambda_package.output_path
  handler      = "lambda_function.lambda_handler"
  runtime      = "python3.9"
  timeout      = 10
  description  = "Function for atlantis which will trigger second(slave) lambda layer in specific environment"
  vpc_config   = {
    subnet_ids         = data.terraform_remote_state.vpc.outputs.private_subnet_ids["vpc0"]["lambda"]
    security_group_ids = [aws_security_group.atlantis-lambda-master-sg.id]
  }
  memory_size       = 256
  dd_api_key_secret = data.terraform_remote_state.vpc.outputs.secrets["vpc0"]["datadog_api_key"]
  environment       = var.environment
}


# this secret will be used for custom token authentication.
# Bitbucket PR and Push plugin for jenkins doens't have any authetication as a  BitBucket webhook also
# this secret will be processed in lambda function
module "secrets_jenkins_redirect" {
  source   = "../../../../../../templates/modules/aws/sm_secret"
  role_arn = module.lambda_jenkins_redirect.execution_role_arn
  secrets  = var.secrets
}

resource "aws_lambda_permission" "apigw_lambda_jenkins" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = "jenkins_redirect"
  principal     = "apigateway.amazonaws.com"

  source_arn = "arn:aws:execute-api:us-west-2:126252960572:${module.rest_api_gateway.gateway_id}/*/*/jenkins/{proxy+}"
}

# this secret will be used for custom token authentication.
# this secret will be processed in lambda function
module "secrets_atlantis_master" {
  source   = "../../../../../../templates/modules/aws/sm_secret"
  role_arn = module.lambda_atlantis_master.execution_role_arn
  secrets  = var.secrets
}

resource "aws_lambda_permission" "apigw_lambda_atlantis" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = "atlantis_trigger_master"
  principal     = "apigateway.amazonaws.com"

  source_arn = "arn:aws:execute-api:us-west-2:126252960572:${module.rest_api_gateway.gateway_id}/*/*/atlantis"
}

### temporarily solution
resource "aws_lambda_layer_version_permission" "lambda_layer_permission_dev" {
  layer_name     = "arn:aws:lambda:us-west-2:126252960572:layer:qcli_1_0_1"
  version_number = 4
  principal      = "702861675511"
  action         = "lambda:GetLayerVersion"
  statement_id   = "share-layer-nextgen-dev"
}

resource "aws_lambda_layer_version_permission" "lambda_layer_permission_int" {
  layer_name     = "arn:aws:lambda:us-west-2:126252960572:layer:qcli_1_0_1"
  version_number = 4
  principal      = "417738154227"
  action         = "lambda:GetLayerVersion"
  statement_id   = "share-layer-nextgen-int"
}

resource "aws_lambda_layer_version_permission" "lambda_layer_permission_perf" {
  layer_name     = "arn:aws:lambda:us-west-2:126252960572:layer:qcli_1_0_1"
  version_number = 4
  principal      = "132868707156"
  action         = "lambda:GetLayerVersion"
  statement_id   = "share-layer-nextgen-perf"
}

resource "aws_lambda_layer_version_permission" "lambda_layer_permission_prod" {
  layer_name     = "arn:aws:lambda:us-west-2:126252960572:layer:qcli_1_0_1"
  version_number = 4
  principal      = "923799771136"
  action         = "lambda:GetLayerVersion"
  statement_id   = "share-layer-nextgen-prod"
}


resource "aws_lambda_layer_version_permission" "lambda_layer_permission_de_int" {
  layer_name     = "arn:aws:lambda:us-west-2:126252960572:layer:qcli_1_0_1"
  version_number = 4
  principal      = "434798608807"
  action         = "lambda:GetLayerVersion"
  statement_id   = "share-layer-de-int"
}


resource "aws_lambda_layer_version_permission" "lambda_layer_permission_de_prod" {
  layer_name     = "arn:aws:lambda:us-west-2:126252960572:layer:qcli_1_0_1"
  version_number = 4
  principal      = "864022835446"
  action         = "lambda:GetLayerVersion"
  statement_id   = "share-layer-de-prod"
}
###

resource "aws_iam_policy" "lambda_invoke_slaves_policy" {
  name        = "atlantis_master_lambda_invoke_policy"
  path        = "/"
  description = "IAM policy for allowing invoke of slave functions"

  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": [
        "lambda:InvokeFunction"
      ],
      "Resource": "arn:aws:lambda:us-west-2:*:function:atlantis_trigger_slave",
      "Effect": "Allow"
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "lambda_logs" {
  role       = module.lambda_atlantis_master.execution_role_name
  policy_arn = aws_iam_policy.lambda_invoke_slaves_policy.arn
}

resource "aws_security_group" "lambda-bb-hook-sg" {
  name        = "lambda-bb-hook-sg"
  description = "Security group for Lambda which redirects bb hook to Jenkins"
  vpc_id      = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
    description = "Whitelist for traffic from nat_gws"
  }
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
    description = "Whitelist for traffic from nat_gws"
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "all"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Whitelist for traffic to anywhere"
  }
}

resource "aws_security_group" "atlantis-lambda-master-sg" {
  name        = "atlantis-lambda-master-sg"
  description = "Security group for Atalntis Master Lambda function"
  vpc_id      = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
    description = "Whitelist for traffic from nat_gws"
  }
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
    description = "Whitelist for traffic from nat_gws"
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "all"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Whitelist for traffic to anywhere"
  }
}