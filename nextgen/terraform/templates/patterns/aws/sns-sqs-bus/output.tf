output "sqs_queue_id" {
  value = tomap({
  for k, v in module.sqs : k => v.sqs_queue_id
  })
}

output "sqs_queue_arn" {
  value = tomap({
  for k, v in module.sqs : k => v.sqs_queue_arn
  })
}

output "sqs_queue_name" {
  value = tomap({
  for k, v in module.sqs : k => v.sqs_queue_name
  })
}


output "sns_topic_arn" {
  value = aws_sns_topic.sns-topic.arn
}

output "sns_topic_id" {
  value = aws_sns_topic.sns-topic.id
}

output "sns_topic_owner" {
  value = aws_sns_topic.sns-topic.owner
}

output "sns_topic_name" {
  value = aws_sns_topic.sns-topic.name
}

