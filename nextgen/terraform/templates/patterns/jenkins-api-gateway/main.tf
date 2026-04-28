resource "aws_apigatewayv2_stage" "jenkins_gw_api_stage" {
  api_id = aws_apigatewayv2_api.jenkins_gw_api.id
  name   = "$default"

  auto_deploy = true
  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.bb-hook-accesss-logs.arn
    format          = "{ \"requestId\":\"$context.requestId\", \"ip\": \"$context.identity.sourceIp\", \"requestTime\":\"$context.requestTime\", \"httpMethod\":\"$context.httpMethod\",\"routeKey\":\"$context.routeKey\", \"status\":\"$context.status\",\"protocol\":\"$context.protocol\", \"responseLength\":\"$context.responseLength\" }"
  }

}

resource "aws_apigatewayv2_api_mapping" "bb-hook-mapping" {
  api_id      = aws_apigatewayv2_api.jenkins_gw_api.id
  domain_name = aws_apigatewayv2_domain_name.bb-hook.id
  stage       = aws_apigatewayv2_stage.jenkins_gw_api_stage.id
}


variable "api_subnet_ids" {
  type = set(string)
}
resource "aws_apigatewayv2_vpc_link" "jenkins_api_gw_vpc_link" {
  name               = "jenkins_api_gw_vpc_link"
  security_group_ids = var.vpc_link_sgs
  subnet_ids         = var.api_subnet_ids
  tags               = {
    Usage = "jenkins_api_gw"
  }
}

resource "aws_apigatewayv2_api" "jenkins_gw_api" {
  name                         = "jenkins_gw_api"
  protocol_type                = "HTTP"
  disable_execute_api_endpoint = true

}


resource "aws_route53_record" "jenkisn-gw-endpoint-record" {
  name    = var.bb_hook_domain_name
  type    = "A"
  zone_id = data.aws_route53_zone.zone.zone_id

  alias {
    name                   = aws_apigatewayv2_domain_name.bb-hook.domain_name_configuration[0].target_domain_name
    zone_id                = aws_apigatewayv2_domain_name.bb-hook.domain_name_configuration[0].hosted_zone_id
    evaluate_target_health = false
  }
}

resource "aws_acm_certificate" "bb-hook-cert" {
  domain_name       = var.bb_hook_domain_name
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}


resource "aws_cloudwatch_log_group" "bb-hook-accesss-logs" {
  name = format("%s-access_logs", var.bb_hook_domain_name)
}

resource "aws_route53_record" "dev-bb-hook-cert-validation" {
  for_each = {
  for dvo in aws_acm_certificate.bb-hook-cert.domain_validation_options : dvo.domain_name => {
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
  zone_id         = data.aws_route53_zone.zone.zone_id
}



data "aws_route53_zone" "zone" {
  name         = var.zone_domain
  private_zone = false
}


resource "aws_apigatewayv2_domain_name" "bb-hook" {

  domain_name = var.bb_hook_domain_name
  domain_name_configuration {

    certificate_arn = aws_acm_certificate.bb-hook-cert.arn
    endpoint_type   = "REGIONAL"
    security_policy = "TLS_1_2"
  }
}


resource "aws_apigatewayv2_route" "jenkins_gw_api_route_build" {
  for_each  = toset(local.route_keys)
  api_id    = aws_apigatewayv2_api.jenkins_gw_api.id
  route_key = each.key
  target    = "integrations/${aws_apigatewayv2_integration.jenkins_gw_api_integration.id}"
}


resource "aws_apigatewayv2_integration" "jenkins_gw_api_integration" {
  depends_on         = [aws_acm_certificate.bb-hook-cert, aws_apigatewayv2_vpc_link.jenkins_api_gw_vpc_link]
  api_id             = aws_apigatewayv2_api.jenkins_gw_api.id
  integration_method = "ANY"
  integration_type   = "HTTP_PROXY"

  integration_uri = var.alb_arn
  connection_type = "VPC_LINK"
  connection_id   = aws_apigatewayv2_vpc_link.jenkins_api_gw_vpc_link.id
  tls_config {
    server_name_to_verify = format("jenkins.%s", var.zone_domain)
  }

  request_parameters = {
    "overwrite:header.host" = format("jenkins.%s", var.zone_domain)
  }
}
