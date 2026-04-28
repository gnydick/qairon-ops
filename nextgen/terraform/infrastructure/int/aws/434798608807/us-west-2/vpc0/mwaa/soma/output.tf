output "eks_node_sg_ids" {
  value = data.terraform_remote_state.vpc.outputs.eks_node_sg_ids["vpc0"]["int0"]
}

output "mwaa-sg-id" {
  value = module.soma_mwaa.mwaa-sg-id
}

output "mwaa-exec-role-arn" {
  value = module.soma_mwaa.mwaa-execution-role-arn
}

output "mwaa-exec-role-name" {
  value = module.soma_mwaa.mwaa-execution-role-name
}
