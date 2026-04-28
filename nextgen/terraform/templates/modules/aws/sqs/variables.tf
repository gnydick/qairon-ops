variable "name_prefix" {
  description = "A unique name beginning with the specified prefix."
  type        = string
}

variable "message_retention_seconds" {
  description = "The number of seconds Amazon SQS retains a message. Integer representing seconds, from 60 (1 minute) to 1209600 (14 days)"
  type        = number
}

variable "max_message_size" {
  description = "The limit of how many bytes a message can contain before Amazon SQS rejects it. An integer from 1024 bytes (1 KiB) up to 262144 bytes (256 KiB)"
  type        = number
}

variable "delay_seconds" {
  description = "The time in seconds that the delivery of all messages in the queue will be delayed. An integer from 0 to 900 (15 minutes)"
  type        = number
}

variable "receive_wait_time_seconds" {
  description = "The time for which a ReceiveMessage call will wait for a message to arrive (long polling) before returning. An integer from 0 to 20 (seconds)"
  type        = number
}

variable "fifo_queue" {
  description = "Boolean designating a FIFO queue"
  type        = bool
}

variable "content_based_deduplication" {
  description = "Enables content-based deduplication for FIFO queues"
  type        = bool
}

variable "create_dlq" {
  description = "Bool operator for creation Dead-Letter queue"
  type = bool
}

variable "tags" {
  description = "A mapping of tags to assign to all resources"
  type = map(any)
}

variable "global_maps" {
  type = map(map(string))
}
variable "global_strings" {}