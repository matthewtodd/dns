terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

data "aws_route53_zone" "zone" {
  name     = var.dns_zone
  provider = aws
}

resource "aws_acm_certificate" "certificate" {
  domain_name = var.dns_zone
  validation_method = "DNS"
  subject_alternative_names = ["www.${var.dns_zone}"]
}

resource "aws_route53_record" "certificate_domain_validation" {
  for_each = {
    for dvo in aws_acm_certificate.certificate.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  }

  zone_id = data.aws_route53_zone.zone.zone_id
  name    = each.value.name
  type    = each.value.type
  ttl     = 60
  records = [each.value.record]

  allow_overwrite = true
}

resource "aws_acm_certificate_validation" "certificate_validation" {
  certificate_arn         = aws_acm_certificate.certificate.arn
  validation_record_fqdns = [for record in aws_route53_record.certificate_domain_validation : record.fqdn]
}

resource "aws_cloudfront_function" "function" {
  name = "redirect-${replace(var.dns_zone, ".", "-")}-to-${replace(var.target_domain, ".", "-")}"
  runtime = "cloudfront-js-2.0"
  publish = true

  code = <<EOF
function handler(event) {
  return {
    statusCode: 307,
    statusDescription: 'Temporary Redirect',
    headers: {
      'location': { 'value': 'https://${var.target_domain}' + event.request.uri }
    }
  };
}
EOF
}

resource "aws_cloudfront_distribution" "distribution" {
  origin {
    domain_name = "example.com"
    origin_id   = "DummyOrigin"
    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "match-viewer"
      origin_ssl_protocols   = ["TLSv1.2"]
    }
  }

  enabled         = true
  is_ipv6_enabled = true

  aliases = [var.dns_zone, "www.${var.dns_zone}"]

  default_cache_behavior {
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    target_origin_id       = "DummyOrigin"
    viewer_protocol_policy = "redirect-to-https"

    function_association {
      event_type   = "viewer-request"
      function_arn = aws_cloudfront_function.function.arn
    }

    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    acm_certificate_arn      = aws_acm_certificate_validation.certificate_validation.certificate_arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }
}

resource "aws_route53_record" "root" {
  zone_id = data.aws_route53_zone.zone.zone_id
  name    = var.dns_zone
  type    = "A"

  alias {
    name    = aws_cloudfront_distribution.distribution.domain_name
    zone_id = aws_cloudfront_distribution.distribution.hosted_zone_id
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "www" {
  zone_id = data.aws_route53_zone.zone.zone_id
  name    = "www.${var.dns_zone}"
  type    = "A"

  alias {
    name    = aws_cloudfront_distribution.distribution.domain_name
    zone_id = aws_cloudfront_distribution.distribution.hosted_zone_id
    evaluate_target_health = false
  }
}
