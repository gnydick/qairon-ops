org             = "qairon"
dept            = "services"
environment     = "prod"
role            = "automation"
config          = "default"
region          = "us-west-2"
provider_region = "us-west-2"


buses = [
  "game-server-event", "leaderboard-metrics-event", "transaction-manager-transactions"
]
sqs_config = {
  game-server-event = {
    message-orchestrator = {
      content_based_deduplication = false,
      delay_seconds               = 0,
      fifo_queue                  = false,
      max_message_size            = 262144,
      message_retention_seconds   = 345600,
      receive_wait_time_seconds   = 0,
      create_dlq                  = true
    }
    int-test = {
      content_based_deduplication = false,
      delay_seconds               = 0,
      fifo_queue                  = false,
      max_message_size            = 262144,
      message_retention_seconds   = 345600,
      receive_wait_time_seconds   = 0,
      create_dlq                  = false
    }
  },
  leaderboard-metrics-event = {
    int-test = {
      content_based_deduplication = false,
      delay_seconds               = 0,
      fifo_queue                  = false,
      max_message_size            = 262144,
      message_retention_seconds   = 345600,
      receive_wait_time_seconds   = 0,
      create_dlq                  = false
    },
    campaign-manager = {
      content_based_deduplication = false,
      delay_seconds               = 0,
      fifo_queue                  = false,
      max_message_size            = 262144,
      message_retention_seconds   = 345600,
      receive_wait_time_seconds   = 0,
      create_dlq                  = true
    }
    quest-manager = {
      content_based_deduplication = false,
      delay_seconds               = 0,
      fifo_queue                  = false,
      max_message_size            = 262144,
      message_retention_seconds   = 345600,
      receive_wait_time_seconds   = 0,
      create_dlq                  = true
    }
  },
  transaction-manager-transactions = {
    int-test = {
      content_based_deduplication = false,
      delay_seconds               = 0,
      fifo_queue                  = false,
      max_message_size            = 262144,
      message_retention_seconds   = 345600,
      receive_wait_time_seconds   = 0,
      create_dlq                  = false
    },
    campaign-manager = {
      content_based_deduplication = false,
      delay_seconds               = 0,
      fifo_queue                  = false,
      max_message_size            = 262144,
      message_retention_seconds   = 345600,
      receive_wait_time_seconds   = 0,
      create_dlq                  = true
    },
    purchase-manager = {
      content_based_deduplication = false,
      delay_seconds               = 0,
      fifo_queue                  = false,
      max_message_size            = 262144,
      message_retention_seconds   = 345600,
      receive_wait_time_seconds   = 0,
      create_dlq                  = true
    }
  }
}


sns_config = {
  game-server-event = {
    fifo_topic = false
  },
  leaderboard-metrics-event = {
    fifo_topic = false
  },
  transaction-manager-transactions = {
    fifo_topic = false
  }
}
