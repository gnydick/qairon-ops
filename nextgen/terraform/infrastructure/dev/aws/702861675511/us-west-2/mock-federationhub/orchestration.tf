module "orchestration-sqs" {
  source = "../../../../../../templates/modules/aws/sqs"
  content_based_deduplication = false
  delay_seconds = 5
  fifo_queue = false
  max_message_size = 262144
  message_retention_seconds = 345600
  name_prefix = "orchestration"
  receive_wait_time_seconds = 0
  tags = {}
  global_maps      = local.global_maps
  global_strings   = local.global_strings
}

module "mock-hub-orchestration" {
  source = "../../../../../../templates/modules/aws/sa-iam-role"
  cluster_oidc_provider = data.terraform_remote_state.vpc.outputs.cluster_oidc_providers["vpc0"]["dev0"]
  cluster_oidc_provider_arn = data.terraform_remote_state.vpc.outputs.cluster_oidc_provider_arns["vpc0"]["dev0"]
  role_name = "mock-hub-orchestration"
  sa = "system:serviceaccount:qairon-cicd:jenkins-orchestration"
}

data "aws_iam_policy_document" "jenkins-sa-orchestration-sqs" {
  statement {
    effect = "Allow"
    actions = [
      "sqs:ChangeMessageVisibility",
      "sqs:CreateQueue",
      "sqs:DeleteMessage",
      "sqs:DeleteQueue",
      "sqs:GetQueueUrl",
      "sqs:ReceiveMessage",
      "sqs:SendMessage"
    ]

    resources = [ module.orchestration-sqs.sqs_queue_arn ]
  }
}

resource "aws_iam_policy" "jenkins-sa-orchestration" {
  policy = data.aws_iam_policy_document.jenkins-sa-orchestration-sqs.json
}

resource "aws_iam_role_policy_attachment" "jenkins-sa-orchestration-policy" {
  policy_arn = aws_iam_policy.jenkins-sa-orchestration.arn
  role = module.mock-hub-orchestration.role_name
}