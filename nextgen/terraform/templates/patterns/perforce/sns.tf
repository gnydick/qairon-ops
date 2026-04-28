resource "aws_sns_topic" "system-alerts-topic" {
  name_prefix = "p4-notifications"
}


resource "aws_sns_topic_subscription" "system-alerts-sub" {
  protocol = "email"
  endpoint  = var.notification_email
  topic_arn = aws_sns_topic.system-alerts-topic.arn
}

output "alerts-topic-arn" {
  value = aws_sns_topic.system-alerts-topic.arn
}