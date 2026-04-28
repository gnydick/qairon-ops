output "rest_api_id" {
  value = aws_api_gateway_rest_api.rest_api.id
}

output "resource_id" {
  value = aws_api_gateway_resource.rest_resource.id
}

output "rest_method_type" {
  value = aws_api_gateway_method.rest_method.http_method
}