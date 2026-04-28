module "atlantis-pattern" {
  source = "../../../../../../../../../../../../../templates/patterns/atlantis"
  cluster_oidc_provider = data.terraform_remote_state.vpc.outputs.cluster_oidc_providers["vpc0"]["prod0"]
  cluster_oidc_provider_arn = data.terraform_remote_state.vpc.outputs.cluster_oidc_provider_arns["vpc0"]["prod0"]
  region = var.region
  service_account = var.serviceaccount
  secrets = var.secrets
}

resource "aws_acm_certificate" "atlantis-prod" {
  domain_name = "atlantis.prod.qairon.com"
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }

}

resource "aws_route53_record" "atlantis-prod" {
  for_each = {
  for dvo in aws_acm_certificate.atlantis-prod.domain_validation_options : dvo.domain_name => {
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
  zone_id         = "Z08330371XA9EDCF0WULR" // TODO need to fix this later
}

