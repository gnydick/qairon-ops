resource "aws_api_gateway_rest_api" "rest_api" {
  api_key_source               = var.rest_api_key_source
  description                  = var.rest_api_description
  name                         = var.name

  endpoint_configuration {
    types = var.endpoint_configuration_types
  }
}

resource "aws_api_gateway_rest_api_policy" "policy" {
  rest_api_id = aws_api_gateway_rest_api.rest_api.id

  policy = base64encode(var.rest_api_resource_policy)
}

resource "aws_api_gateway_resource" "rest_resource" {
  parent_id   = aws_api_gateway_rest_api.rest_api.root_resource_id
  path_part   = var.http_path
  rest_api_id = aws_api_gateway_rest_api.rest_api.id
}

resource "aws_api_gateway_method" "rest_method" {
  api_key_required     = true
  authorization        = var.auth_type
  authorization_scopes = var.auth_scope
  http_method          = var.http_method
  resource_id          = aws_api_gateway_resource.rest_resource.id
  rest_api_id          = aws_api_gateway_rest_api.rest_api.id
}

resource "aws_api_gateway_method_response" "response_200" {
  rest_api_id = aws_api_gateway_rest_api.rest_api.id
  resource_id = aws_api_gateway_resource.rest_resource.id
  http_method = aws_api_gateway_method.rest_method.http_method
  status_code = "200"

  response_models = var.response_models
}

