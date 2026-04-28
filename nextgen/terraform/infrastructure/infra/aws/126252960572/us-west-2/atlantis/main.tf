###
### Lambda function
###
data "archive_file" "python_lambda_package" {
  type        = "zip"
  source_file = "${path.module}/lambda_function.py"
  output_path = "${path.module}/function.zip"
}

module "lambda_atlantis_slave" {
  source           = "../../../../../../templates/modules/aws/lambda"
  name             = "atlantis_trigger_slave"
  archive_path     = data.archive_file.python_lambda_package.output_path
  handler          = "lambda_function.lambda_handler"
  memory_size      = 128
  runtime          = "python3.9"
  timeout          = 10
  description      = "Function for atlantis which will be second(slave) layer for master lambda"
  vpc_config       = {
    subnet_ids         = data.terraform_remote_state.vpc.outputs.private_subnet_ids["vpc0"]["lambda"]
    security_group_ids = [aws_security_group.atlantis-lambda-slave-sg.id]
  }
  dd_api_key_secret = data.terraform_remote_state.vpc.outputs.secrets["vpc0"]["datadog_api_key"]
  environment       = var.environment
}

resource "aws_lambda_permission" "atlantis_lambda_slave_permission" {
  statement_id  = "AllowExecutionFromMasterLambda"
  action        = "lambda:InvokeFunction"
  function_name = "atlantis_trigger_slave"
  principal     = "arn:aws:iam::126252960572:root"
}

resource "aws_security_group" "atlantis-lambda-slave-sg" {
  name        = "atlantis-lambda-slave-sg"
  description = "Security group for Atalntis Master Lambda function"
  vpc_id      = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "all"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Whitelist for traffic to anywhere"
  }
}

###
###
###