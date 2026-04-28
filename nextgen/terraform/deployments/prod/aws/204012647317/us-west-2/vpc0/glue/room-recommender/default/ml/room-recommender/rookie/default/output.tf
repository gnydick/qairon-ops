output "jobset_bucket_names" {
  value = data.terraform_remote_state.room-recommender.outputs.jobset_bucket_names
}

output "jobset_bucket_arns" {
  value = data.terraform_remote_state.room-recommender.outputs.jobset_bucket_arns
}

output "job_arn" {
  value = module.job.job_arn
}

output "job_name" {
  value = module.job.job_name
}

output "role_arn" {
  value = module.job.role_arn
}
