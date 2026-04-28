module "kms-emr-cert" {
  for_each   = var.configuration_names
  source     = "../../../../../../../../templates/modules/aws/kms-stored-in-aws-atrest-s3-only"
  account_id = data.aws_caller_identity.core-lib.account_id
  key_alias  = each.key
  region     = var.region
}

#module "cert" {
#  for_each    = var.configuration_names
#  source      = "../../../../../../../../templates/modules/aws/acm_cert"
#  domain_name = var.configuration_to_domain[each.key]
#  zone_id     = data.terraform_remote_state.route53.outputs.public_hosted_zone_id
#}

data "aws_acm_certificate" "wildcard" {
  domain      = "*.data.imvu.com"
  statuses    = ["ISSUED"]
  most_recent = true
  types       = ["AMAZON_ISSUED"]

}


resource "aws_emr_security_configuration" "sec-conf" {
  depends_on = [data.aws_acm_certificate.wildcard]
  for_each   = var.configuration_names
  name       = each.key

  configuration = <<EOF
{
  "EncryptionConfiguration": {
    "InTransitEncryptionConfiguration": {
      "TLSCertificateConfiguration": {
        "CertificateProviderType": "PEM",
        "S3Object": "s3://imvu-emr-config/infrastructure/prod/aws/864022835446/us-west-2/data-prod-vpc/emr/security_configurations/wildcard.zip"
      }
    },
    "EnableInTransitEncryption": true,
    "EnableAtRestEncryption": false
  }
}
EOF
}
