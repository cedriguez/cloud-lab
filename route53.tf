resource "aws_route53_zone" "main" {
  name = "noflowa.com"

  tags = { Name = "noflowa.com" }
}

resource "aws_route53_record" "app" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "cloudlab"
  type    = "A"
  ttl     = "300"
  records = [aws_eip.web.public_ip]
}
