output "gateway_id" {
  value = aws_api_gateway_rest_api.rest_api.id
}

output "gateway_arn" {
  value = aws_api_gateway_rest_api.rest_api.arn
}

output "root_resource_id" {
  value = aws_api_gateway_rest_api.rest_api.root_resource_id
}