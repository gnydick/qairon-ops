locals {
  email_addr = format("%s@%s",var.email, var.full_domain)
}

resource "aws_ses_configuration_set" "domain-configuration" {
  name = var.base_domain
  reputation_metrics_enabled = true
  sending_enabled = var.sending_enabled
  delivery_options {
    tls_policy = "Require"
  }
}

resource "aws_ses_domain_identity" "domain-identity" {
  domain = var.full_domain
}

resource "aws_ses_domain_mail_from" "domain-mail-from" {
  depends_on = [aws_ses_domain_identity.domain-identity]
  domain           = aws_ses_domain_identity.domain-identity.domain
  mail_from_domain = format("bounce.%s",aws_ses_domain_identity.domain-identity.domain)
  behavior_on_mx_failure = "RejectMessage"
}

resource "aws_ses_domain_dkim" "domain-dkim" {
  depends_on = [aws_ses_domain_identity.domain-identity]
  domain = aws_ses_domain_identity.domain-identity.domain
}

resource "aws_ses_domain_identity_verification" "domain-identity-verification" {
  depends_on = [aws_route53_record.domain-verification-record]
  domain = aws_ses_domain_identity.domain-identity.domain
  timeouts {
    create = "2m"
  }
}

resource "aws_route53_record" "domain-ns" {
  name    = var.full_domain
  type    = "NS"
  ttl = "30"
  zone_id = var.zone_id
  records = data.aws_route53_zone.email-zone.name_servers
}


resource "aws_route53_record" "domain-verification-record" {
  count = 3
  depends_on = [aws_ses_domain_dkim.domain-dkim]
  name    = format("%s._domainkey", element(aws_ses_domain_dkim.domain-dkim.dkim_tokens, count.index))
  type    = "CNAME"
  zone_id = var.zone_id
  ttl = 30
  records =[ format("%s.dkim.amazonses.com", element(aws_ses_domain_dkim.domain-dkim.dkim_tokens, count.index))]
}

resource "aws_ses_email_identity" "email-identity" {
  domain = var.full_domain
  email = local.email_addr
}


resource "aws_route53_record" "mail-from-mx" {
  zone_id = var.zone_id
  name    = aws_ses_domain_mail_from.domain-mail-from.mail_from_domain
  type    = "MX"
  ttl     = "600"
  records = ["10 feedback-smtp.us-east-1.amazonses.com"] # Change to the region in which `aws_ses_domain_identity.example` is created
}

resource "aws_route53_record" "mail-from-txt" {
  zone_id = var.zone_id
  name    = aws_ses_domain_mail_from.domain-mail-from.mail_from_domain
  type    = "TXT"
  ttl     = "600"
  records = ["v=spf1 include:amazonses.com -all"]
}