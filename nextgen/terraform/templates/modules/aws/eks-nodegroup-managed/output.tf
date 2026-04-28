output "launch_template_latest_version" {
  description = "The ID of the launch template"
  value       = aws_launch_template.cluster.latest_version
}

output "launch_template_arn" {
  description = "ARN of the launch template"
  value       = aws_launch_template.cluster.arn
}

output "nodegroup_name" {
  description = "Name of the AutoScaling Group"
  value       = aws_eks_node_group.nodegroup.node_group_name
}

output "nodegroup_arn" {
  description = "ARN of the AutoScaling Group"
  value       = aws_eks_node_group.nodegroup.arn
}

output "workers_role_arn" {
  description = "ARN of the worker nodes IAM role"
  value       = aws_iam_role.node_role.arn
}

output "workers_role_name" {
  description = "Name of the worker nodes IAM role"
  value       = aws_iam_role.node_role.name
}

output "security_group_id" {
  value = aws_security_group.nodegroup-sg.id
}
