# Create a wildcard SSL/TLS certificate
resource "aws_acm_certificate" "project17" {
  domain_name       = "*.samueldomain.dpdns.org"
  validation_method = "DNS"
}

# Look up the existing public Route 53 hosted zone
data "aws_route53_zone" "project17" {
  name         = "samueldomain.dpdns.org"
  private_zone = false
}

# Create DNS records required for certificate validation
resource "aws_route53_record" "project17" {
  for_each = {
    for dvo in aws_acm_certificate.project17.domain_validation_options : dvo.domain_name => {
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
  zone_id         = data.aws_route53_zone.project17.zone_id
}

# Validate the certificate through DNS
resource "aws_acm_certificate_validation" "project17" {
  certificate_arn = aws_acm_certificate.project17.arn
  validation_record_fqdns = [
    for record in aws_route53_record.project17 : record.fqdn
  ]
}

# Create DNS alias record for Tooling

resource "aws_route53_record" "tooling" {
  zone_id = data.aws_route53_zone.project17.zone_id
  name    = "tooling.samueldomain.dpdns.org"
  type    = "A"

  alias {
    name                   = module.alb.external_alb_dns_name
    zone_id                = module.alb.external_alb_zone_id
    evaluate_target_health = true
  }
}

# Create DNS alias record for WordPress

resource "aws_route53_record" "wordpress" {
  zone_id = data.aws_route53_zone.project17.zone_id
  name    = "wordpress.samueldomain.dpdns.org"
  type    = "A"

  alias {
    name                   = module.alb.external_alb_dns_name
    zone_id                = module.alb.external_alb_zone_id
    evaluate_target_health = true
  }
}
