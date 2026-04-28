variable "sqs_config" {
  type = map(map(object({
    content_based_deduplication = bool,
    delay_seconds               = number,
    fifo_queue                  = bool,
    max_message_size            = number,
    message_retention_seconds   = number,
    receive_wait_time_seconds   = number,
    create_dlq                  = bool

  })))
}

variable "sns_config" {
  type = map(object({
    fifo_topic = bool,
  }))
}

variable "buses" {
  type = set(string)
}