# SQS, IAM Role, IAM Policy
locals {
  formatted_name_prefix = var.name_prefix
}

module "sqs" {
  for_each = var.sqs_config
  source                      = "../../../modules/aws/sqs"
  global_maps                 = var.global_maps
  global_strings              = var.global_strings
  name_prefix                 = format("%s-%s-", local.formatted_name_prefix, each.key)
  content_based_deduplication = each.value["content_based_deduplication"]
  delay_seconds               = each.value["delay_seconds"]
  fifo_queue                  = each.value["fifo_queue"]
  max_message_size            = each.value["max_message_size"]
  message_retention_seconds   = each.value["message_retention_seconds"]
  receive_wait_time_seconds   = each.value["receive_wait_time_seconds"]
  create_dlq                  = each.value["create_dlq"]
  tags = {}

}

resource "aws_sns_topic" "sns-topic" {
  name_prefix = local.formatted_name_prefix
  fifo_topic  = var.sns_config["fifo_topic"]
}

resource "aws_sns_topic_subscription" "sns-to-sqs-service" {
  for_each = var.sqs_config
  endpoint      = module.sqs[each.key].sqs_queue_arn
  protocol      = "sqs"
  topic_arn     = aws_sns_topic.sns-topic.arn
  filter_policy = data.template_file.service-subscription-policy.rendered
}




resource "aws_sqs_queue_policy" "sns-enqueueing" {
  for_each = var.sqs_config
  queue_url = module.sqs[each.key].sqs_queue_id
  policy    = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "sns-to-sqs",
      "Action": [
         "sqs:SendMessage",
          "sqs:ListQueues"
      ],
      "Principal": {
        "Service": "sns.amazonaws.com"
      },
      "Effect": "Allow",
      "Resource": ["${module.sqs[each.key].sqs_queue_arn}"],
      "Condition": {
        "ArnEquals": {
          "aws:SourceArn": "${aws_sns_topic.sns-topic.arn}"
        }
      }
    }
  ]
}
EOF
}




resource "aws_iam_policy" "sns-consumer" {
  name_prefix = local.formatted_name_prefix
  policy      = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "sns",
      "Action": [
        "*"
      ],
      "Effect": "Allow",
      "Resource": [
        "${aws_sns_topic.sns-topic.arn}"
      ]
    }
  ]
}
EOF
}




