output "bucket-name" {
  value = module.bucket.bucket_name
}

output "emr-role-arn" {
  value = data.aws_iam_role.emr-from-ec2
}

output "cust-role-arn" {
  value = local.trel-role-arn
}
