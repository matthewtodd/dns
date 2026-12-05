resource "aws_route53_zone" "com_matthewtodd" {
  name = "matthewtodd.com"
}

output "com_matthewtodd_name_servers" {
  value = aws_route53_zone.com_matthewtodd.name_servers
}

module "com_matthewtodd_http" {
  source        = "./modules/http-redirect"
  dns_zone      = "matthewtodd.com"
  target_domain = "matthewtodd.org"
  function_name = "redirect-matthewtodd-com-to-matthewtodd-org"
}

moved {
  from = aws_acm_certificate.com_matthewtodd_redirect_cert
  to = module.com_matthewtodd_http.aws_acm_certificate.certificate
}

moved {
  from = aws_route53_record.com_matthewtodd_cert_validation
  to = module.com_matthewtodd_http.aws_route53_record.certificate_domain_validation
}

moved {
  from = aws_acm_certificate_validation.com_matthewtodd_cert
  to = module.com_matthewtodd_http.aws_acm_certificate_validation.certificate_validation
}

moved {
  from = aws_cloudfront_function.com_matthewtodd_redirect
  to = module.com_matthewtodd_http.aws_cloudfront_function.function
}

moved {
  from = aws_cloudfront_distribution.com_matthewtodd_redirect_distribution
  to = module.com_matthewtodd_http.aws_cloudfront_distribution.distribution
}

moved {
  from = aws_route53_record.com_matthewtodd_a
  to = module.com_matthewtodd_http.aws_route53_record.root
}

moved {
  from = aws_route53_record.com_matthewtodd_www
  to = module.com_matthewtodd_http.aws_route53_record.www
}

module "com_matthewtodd_icloud" {
  source       = "./modules/icloud-custom-email-domain"
  dns_zone     = "matthewtodd.com"
  apple_domain = "OV6hdxtj1YUKXaWo"
}
