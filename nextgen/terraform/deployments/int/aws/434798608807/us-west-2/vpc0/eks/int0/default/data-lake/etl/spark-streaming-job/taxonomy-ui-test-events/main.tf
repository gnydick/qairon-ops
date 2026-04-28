module "streaming_job" {
  source                    = "../../../../../../../../../../../../../templates/patterns/spark-streaming-job"
  cluster_oidc_provider     = data.terraform_remote_state.vpc.outputs.cluster_oidc_providers["vpc0"]["int0"]
  cluster_oidc_provider_arn = data.terraform_remote_state.vpc.outputs.cluster_oidc_provider_arns["vpc0"]["int0"]
  region                    = var.region
  service_account           = var.service_account
  role_name                 = var.job_name
}

# Currently there are no need to use serviceAccount role for spark-streaming jobs. The authentication still happens by using node-role
# https://hadoop.apache.org/docs/stable/hadoop-aws/tools/hadoop-aws/delegation_tokens.html
# I tried to use options from above, seems like our hadoop-aws library is outdated and doesn't support this code


#data "aws_iam_policy_document" "policy" {
#
#  statement {
#    actions = [
#      "s3:*"
#    ]
#    effect    = "Allow"
#    resources = [
#      data.terraform_remote_state.shared-s3-artifacts.outputs.artifact_bucket_arn,
#      "${data.terraform_remote_state.shared-s3-artifacts.outputs.artifact_bucket_arn}/*"
#    ]
#  }
#  # todo: add statement for streaming logs bucket
#
#}
#
#resource "aws_iam_policy" "spark-streaming-job-perms" {
#  policy      = data.aws_iam_policy_document.policy.json
#  name_prefix = format("%s-%s", var.job_name, "perms")
#}
#
#resource "aws_iam_role_policy_attachment" "spark-streaming-job-perms-attachment" {
#  policy_arn = aws_iam_policy.spark-streaming-job-perms.arn
#  role       = module.streaming_job.iam_role_name
#}


