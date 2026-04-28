output "vpc-endpoint-sg-id" {
  value = aws_security_group.vpc-endpoint.id
}

output "dns_entry" {
  value = aws_vpc_endpoint.vpc-endpoint.dns_entry
}