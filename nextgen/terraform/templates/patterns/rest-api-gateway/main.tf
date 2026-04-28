# restrict usage of rest API with api_policy or WITH AWS WAF WebACL list


### Basis of API Gateway

resource "aws_api_gateway_rest_api" "rest_api" {
  name              = var.name
  put_rest_api_mode = "merge"

  endpoint_configuration {
    types = ["REGIONAL"]
  }
}


data "aws_iam_policy_document" "api_gateway_policy" {
  version = "2012-10-17"

  statement {
    actions = [
      "execute-api:Invoke",
    ]
    effect = "Allow"

    principals {
      type        = "*"
      identifiers = ["*"]
    }
    resources = ["*"]

  }

  statement {
    actions = [
      "execute-api:Invoke",
    ]
    effect = "Deny"

    principals {
      type        = "*"
      identifiers = ["*"]
    }
    condition {
      test     = "NotIpAddress"
      variable = "aws:SourceIp"

      values = var.bitbucket_cidrs
    }
    resources = ["*"]

  }
}

resource "aws_api_gateway_rest_api_policy" "rest_api_policy" {
  rest_api_id = aws_api_gateway_rest_api.rest_api.id
  policy      = data.aws_iam_policy_document.api_gateway_policy.json
}

###

### Jenkins integration

resource "aws_api_gateway_resource" "jenkins" {
  parent_id   = aws_api_gateway_rest_api.rest_api.root_resource_id
  path_part   = "jenkins"
  rest_api_id = aws_api_gateway_rest_api.rest_api.id
}

resource "aws_api_gateway_resource" "jenkins_proxy" {
  parent_id   = aws_api_gateway_resource.jenkins.id
  path_part   = "{proxy+}"
  rest_api_id = aws_api_gateway_rest_api.rest_api.id
}

resource "aws_api_gateway_method" "jenkins" {
  authorization = "NONE"
  http_method   = "ANY"
  resource_id   = aws_api_gateway_resource.jenkins.id
  rest_api_id   = aws_api_gateway_rest_api.rest_api.id
}

resource "aws_api_gateway_method" "jenkins_proxy" {
  authorization = "NONE"
  http_method   = "ANY"
  resource_id   = aws_api_gateway_resource.jenkins_proxy.id
  rest_api_id   = aws_api_gateway_rest_api.rest_api.id
}

resource "aws_api_gateway_integration" "jenkins" {
  rest_api_id = aws_api_gateway_rest_api.rest_api.id
  resource_id = aws_api_gateway_resource.jenkins.id
  http_method = aws_api_gateway_method.jenkins.http_method
  type        = "MOCK"
}

resource "aws_api_gateway_integration" "jenkins_proxy" {
  rest_api_id             = aws_api_gateway_rest_api.rest_api.id
  resource_id             = aws_api_gateway_resource.jenkins_proxy.id
  http_method             = aws_api_gateway_method.jenkins_proxy.http_method
  integration_http_method = "ANY"
  type                    = "AWS_PROXY"
  uri                     = var.jenkins_invoke_arn
}

###

### Atlantis integration

resource "aws_api_gateway_resource" "atlantis" {
  parent_id   = aws_api_gateway_rest_api.rest_api.root_resource_id
  path_part   = "atlantis"
  rest_api_id = aws_api_gateway_rest_api.rest_api.id
}

resource "aws_api_gateway_method" "atlantis" {
  authorization = "NONE"
  http_method   = "ANY"
  resource_id   = aws_api_gateway_resource.atlantis.id
  rest_api_id   = aws_api_gateway_rest_api.rest_api.id
}

resource "aws_api_gateway_integration" "atlantis" {
  rest_api_id             = aws_api_gateway_rest_api.rest_api.id
  resource_id             = aws_api_gateway_resource.atlantis.id
  http_method             = aws_api_gateway_method.atlantis.http_method
  integration_http_method = "ANY"
  type                    = "AWS_PROXY"
  uri                     = var.atlantis_invoke_arn
}
###


### Deployment of API
resource "aws_api_gateway_deployment" "release_deployment" {
  depends_on = [aws_api_gateway_rest_api_policy.rest_api_policy]
  rest_api_id = aws_api_gateway_rest_api.rest_api.id

  triggers = {
    # NOTE: The configuration below will satisfy ordering considerations,
    #       but not pick up all future REST API changes. More advanced patterns
    #       are possible, such as using the filesha1() function against the
    #       Terraform configuration file(s) or removing the .id references to
    #       calculate a hash against whole resources. Be aware that using whole
    #       resources will show a difference after the initial implementation.
    #       It will stabilize to only change when resources change afterwards.
    redeployment = sha1(jsonencode([
      aws_api_gateway_resource.jenkins_proxy.id,
      aws_api_gateway_method.jenkins_proxy.id,
      aws_api_gateway_integration.jenkins_proxy.id,
      aws_api_gateway_resource.atlantis.id,
      aws_api_gateway_method.atlantis.id,
      aws_api_gateway_integration.atlantis.id,
      var.bitbucket_cidrs
    ]))
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_api_gateway_stage" "release_stage" {
  depends_on    = [aws_cloudwatch_log_group.release_stage_log_group, aws_iam_role.rest_api_logs_role]
  deployment_id = aws_api_gateway_deployment.release_deployment.id
  rest_api_id   = aws_api_gateway_rest_api.rest_api.id
  stage_name    = "release"
}

resource "aws_api_gateway_method_settings" "release" {
  rest_api_id = aws_api_gateway_rest_api.rest_api.id
  stage_name  = aws_api_gateway_stage.release_stage.stage_name
  method_path = "*/*"

  settings {
    metrics_enabled    = true
    logging_level      = "INFO"
    data_trace_enabled = true
  }
}

resource "aws_api_gateway_base_path_mapping" "example" {
  api_id      = aws_api_gateway_rest_api.rest_api.id
  stage_name  = aws_api_gateway_stage.release_stage.stage_name
  domain_name = aws_api_gateway_domain_name.rest_api_domain_name.domain_name
}
###


### Logging
resource "aws_api_gateway_account" "rest_api_account" {
  cloudwatch_role_arn = aws_iam_role.rest_api_logs_role.arn
}

resource "aws_cloudwatch_log_group" "release_stage_log_group" {
  name              = "API-Gateway-Execution-Logs_${aws_api_gateway_rest_api.rest_api.id}/release"
  retention_in_days = 90
}

resource "aws_iam_role" "rest_api_logs_role" {
  name                  = "RestApiPushLogsRole"
  description           = "IAM role to allow push API gateway logs into cloudwatch"
  assume_role_policy    = data.aws_iam_policy_document.rest_api_assume.json
  force_detach_policies = true
}

data "aws_iam_policy_document" "rest_api_assume" {
  statement {
    actions = [
      "sts:AssumeRole",
    ]

    principals {
      type        = "Service"
      identifiers = ["apigateway.amazonaws.com"]
    }
  }
}


resource "aws_iam_role_policy_attachment" "rest_api_role_attachment" {
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonAPIGatewayPushToCloudWatchLogs"
  role       = aws_iam_role.rest_api_logs_role.name
}
###

### ACM and ROUTE53

resource "aws_acm_certificate" "rest_api_cert" {
  domain_name       = var.domain_name
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_route53_record" "rest_api_cert_validation" {
  for_each = {
  for dvo in aws_acm_certificate.rest_api_cert.domain_validation_options : dvo.domain_name => {
    name   = dvo.resource_record_name
    record = dvo.resource_record_value
    type   = dvo.resource_record_type
  }
  }

  allow_overwrite = true
  name            = each.value.name
  records         = [each.value.record]
  ttl             = 60
  type            = each.value.type
  zone_id         = var.zone_id
}


resource "aws_api_gateway_domain_name" "rest_api_domain_name" {
  depends_on               = [aws_acm_certificate_validation.rest_api_cert_validation]
  domain_name              = var.domain_name
  regional_certificate_arn = aws_acm_certificate.rest_api_cert.arn

  endpoint_configuration {
    types = ["REGIONAL"]
  }
}


resource "aws_route53_record" "rest_api_domain_record" {
  name    = aws_api_gateway_domain_name.rest_api_domain_name.domain_name
  type    = "A"
  zone_id = var.zone_id

  alias {
    evaluate_target_health = true
    name                   = aws_api_gateway_domain_name.rest_api_domain_name.regional_domain_name
    zone_id                = aws_api_gateway_domain_name.rest_api_domain_name.regional_zone_id
  }
}

# Helps to avoid "not yet issued" error
resource "aws_acm_certificate_validation" "rest_api_cert_validation" {
  certificate_arn         = aws_acm_certificate.rest_api_cert.arn
  validation_record_fqdns = [for record in aws_route53_record.rest_api_cert_validation : record.fqdn]
}
###
