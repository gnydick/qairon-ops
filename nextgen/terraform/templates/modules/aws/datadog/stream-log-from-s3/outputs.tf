output "secrets" {
  value = module.secrets.secrets
}

output "stream-outputs" {
  value = aws_cloudformation_stack.kinesis-log-streamer.outputs
}


output "trigger_id" {
  value = aws_s3_bucket_notification.my_bucket_notification.id
}

output "trigger_bucket" {
  value = aws_s3_bucket_notification.my_bucket_notification.bucket
}


output "trigger_function" {
  value = aws_s3_bucket_notification.my_bucket_notification.lambda_function
}

output "trigger_topic" {
  value = aws_s3_bucket_notification.my_bucket_notification.topic
}