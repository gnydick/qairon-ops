resource "aws_sqs_queue" "sqs" {
  name_prefix                 = var.name_prefix
  message_retention_seconds   = var.message_retention_seconds
  max_message_size            = var.max_message_size
  delay_seconds               = var.delay_seconds
  receive_wait_time_seconds   = var.receive_wait_time_seconds
  fifo_queue                  = var.fifo_queue
  content_based_deduplication = var.content_based_deduplication
  redrive_policy              = var.create_dlq ? jsonencode({
    deadLetterTargetArn = aws_sqs_queue.dlq[0].arn
    maxReceiveCount     = 4
  }) : ""
  tags =  merge(var.tags, { "dlq" : false })
}

resource "aws_sqs_queue" "dlq" {
  count                       = var.create_dlq ? 1 : 0
  name_prefix                 = "${var.name_prefix}dlq-"
  message_retention_seconds   = var.message_retention_seconds
  max_message_size            = var.max_message_size
  delay_seconds               = var.delay_seconds
  receive_wait_time_seconds   = var.receive_wait_time_seconds
  fifo_queue                  = var.fifo_queue
  content_based_deduplication = var.content_based_deduplication
  tags                        = merge(var.tags, { "dlq" : true })
}

data "aws_arn" "sqs" {
  arn = aws_sqs_queue.sqs.arn
}