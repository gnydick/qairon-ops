locals {
  human_name = "${var.rest_api_name}_${var.stage}"
}

resource "aws_api_gateway_stage" "stage" {
  deployment_id = aws_api_gateway_deployment.rest_deployment.id
  rest_api_id = var.rest_api_id

  stage_name = var.stage
}

resource "aws_api_gateway_deployment" "rest_deployment" {
  rest_api_id = var.rest_api_id

  triggers = {
    deployed_at = timestamp()
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_api_gateway_api_key" "key" {
  name        = local.human_name
}

resource "aws_api_gateway_usage_plan_key" "usage_plan_key" {
  key_type      = "API_KEY"
  key_id        = aws_api_gateway_api_key.key.id
  usage_plan_id = aws_api_gateway_usage_plan.usage_plan.id
}

resource "aws_api_gateway_usage_plan" "usage_plan" {
  name        = local.human_name

  api_stages {
    api_id = var.rest_api_id
    stage  = aws_api_gateway_stage.stage.stage_name
  }

  quota_settings {
    limit  = var.usage_plan_quota_limit
    offset = var.usage_plan_quota_offset
    period = var.usage_plan_quota_period
  }

  throttle_settings {
    burst_limit = var.usage_plan_throttle_burst_limit
    rate_limit  = var.usage_plan_throttle_rate_limit
  }
}

output "stage_name" {
  value = aws_api_gateway_stage.stage.stage_name
}