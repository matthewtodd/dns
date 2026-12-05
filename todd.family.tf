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

module "family_todd_icloud" {
  source       = "./modules/icloud-custom-email-domain"
  dns_zone     = "todd.family"
  apple_domain = "nQiZ7uxKAyz9V2IP"
}
