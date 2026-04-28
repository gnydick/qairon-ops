resource "aws_lambda_function" "lambda" {
  description   = "${var.name} lambda function"
  function_name = var.name

  memory_size   = var.memory_size
  image_uri     = var.image_uri
  timeout       = var.timeout

  package_type  = "Image"
  role          = var.role_arn

  vpc_config {
    security_group_ids = var.vpc_config_security_group_ids
    subnet_ids         = var.vpc_config_subnet_ids
  }

  environment {
    variables = var.env_variables
  }
}