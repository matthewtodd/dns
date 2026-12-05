resource "aws_route53_zone" "family_todd" {
 name = "todd.family"
}

output "family_todd_name_servers" {
  value = aws_route53_zone.family_todd.name_servers
}

module "family_todd_http" {
  source        = "./modules/http-redirect"
  dns_zone      = "todd.family"
  target_domain = "matthewtodd.org"
  function_name = "redirect-todd-family-to-matthewtodd-org"
}

moved {
  from = aws_acm_certificate.family_todd_redirect_cert
  to = module.family_todd_http.aws_acm_certificate.certificate
}

moved {
  from = aws_route53_record.family_todd_cert_validation
  to = module.family_todd_http.aws_route53_record.certificate_domain_validation
}

moved {
  from = aws_acm_certificate_validation.family_todd_cert
  to = module.family_todd_http.aws_acm_certificate_validation.certificate_validation
}

moved {
  from = aws_cloudfront_function.family_todd_redirect
  to = module.family_todd_http.aws_cloudfront_function.function
}

moved {
  from = aws_cloudfront_distribution.family_todd_redirect_distribution
  to = module.family_todd_http.aws_cloudfront_distribution.distribution
}

moved {
  from = aws_route53_record.family_todd_a
  to = module.family_todd_http.aws_route53_record.root
}

moved {
  from = aws_route53_record.family_todd_www
  to = module.family_todd_http.aws_route53_record.www
}

module "family_todd_icloud" {
  source       = "./modules/icloud-custom-email-domain"
  dns_zone     = "todd.family"
  apple_domain = "nQiZ7uxKAyz9V2IP"
}
