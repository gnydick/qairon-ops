module "atlantis-pattern" {
  source = "../../../../../../../../../../../../../templates/patterns/atlantis"
  cluster_oidc_provider = data.terraform_remote_state.vpc.outputs.cluster_oidc_providers["vpc0"]["int0"]
  cluster_oidc_provider_arn = data.terraform_remote_state.vpc.outputs.cluster_oidc_provider_arns["vpc0"]["int0"]
  region = var.region
  service_account = var.serviceaccount
  secrets = var.secrets
}

resource "aws_acm_certificate" "atlantis-int" {
  domain_name = "atlantis.int.de.imvu.gen2.ops.tl"
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }

}

resource "aws_route53_record" "atlantis-int" {
  for_each = {
  for dvo in aws_acm_certificate.atlantis-int.domain_validation_options : dvo.domain_name => {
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
  zone_id         = "Z088510839YFL7PVQGD4C" // TODO need to fix this later
}

