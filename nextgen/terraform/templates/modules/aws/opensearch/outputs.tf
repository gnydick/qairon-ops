output "domain_endpoint" {
  value = aws_opensearch_domain.default.endpoint
}

output "kibana_url" {
  value = aws_opensearch_domain.default.kibana_endpoint
}