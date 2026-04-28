output host_resource_group_name {
  value = var.host_resource_group_name
}

output "host_resource_group_arn" {
  value = aws_cloudformation_stack.stack.outputs["ResourceGroupArn"]
}
