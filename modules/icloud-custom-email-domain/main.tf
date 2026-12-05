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

resource "aws_route53_record" "mx" {
  zone_id = data.aws_route53_zone.zone.zone_id
  name    = var.dns_zone
  type    = "MX"
  ttl     = 3600
  records = [
    "10 mx01.mail.icloud.com.",
    "10 mx02.mail.icloud.com."
  ]
}

resource "aws_route53_record" "spf" {
  zone_id = data.aws_route53_zone.zone.zone_id
  name    = var.dns_zone
  type    = "SPF"
  ttl     = 3600
  records = ["v=spf1 redirect=icloud.com"]
}

resource "aws_route53_record" "txt" {
  zone_id = data.aws_route53_zone.zone.zone_id
  name    = var.dns_zone
  type    = "TXT"
  ttl     = 3600
  records = [
    "apple-domain=${var.apple_domain}",
    "v=spf1 redirect=icloud.com"
  ]
}

resource "aws_route53_record" "dmarc" {
  zone_id = data.aws_route53_zone.zone.zone_id
  name    = "_dmarc.${var.dns_zone}"
  type    = "TXT"
  ttl     = 3600
  records = ["v=DMARC1; p=reject"]
}

resource "aws_route53_record" "dkim" {
  zone_id = data.aws_route53_zone.zone.zone_id
  name    = "sig1._domainkey.${var.dns_zone}"
  type    = "CNAME"
  ttl     = 3600
  records = ["sig1.dkim.${var.dns_zone}.at.icloudmailadmin.com."]
}
