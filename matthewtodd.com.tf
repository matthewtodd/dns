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

module "com_matthewtodd_icloud" {
  source       = "./modules/icloud-custom-email-domain"
  dns_zone     = "matthewtodd.com"
  apple_domain = "OV6hdxtj1YUKXaWo"
}
