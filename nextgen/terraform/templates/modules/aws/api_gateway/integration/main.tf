resource "aws_api_gateway_integration" "integration" {
  connection_type         = var.connection_type
  content_handling        = var.content_handling
  http_method             = var.http_method
  integration_http_method = var.integration_method
  passthrough_behavior    = var.passthrough_behavior

  request_templates = {
    "application/json" = base64encode(var.request_template)
  }

  request_parameters   = var.integration_request_parameters
  resource_id          = var.rest_api_resource_id
  rest_api_id          = var.rest_api_id
  timeout_milliseconds = var.integration_timeout_ms
  type                 = var.integration_type
  uri                  = var.integration_uri
}

resource "aws_api_gateway_integration_response" "response" {
  rest_api_id = var.rest_api_id
  resource_id = var.rest_api_resource_id
  http_method = var.http_method

  status_code = var.integration_response_status_code
}