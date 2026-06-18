output "public_ip" {
  description = "IP publique du serveur web"
  value       = aws_instance.web.public_ip
}

output "public_dns" {
  description = "DNS public du serveur web"
  value       = aws_instance.web.public_dns
}

output "db_endpoint" {
  description = "Endpoint de la base PostgreSQL"
  value       = aws_db_instance.main.address
}

output "db_password" {
  description = "Mot de passe de la base"
  value       = random_password.db.result
  sensitive   = true
}

output "ecr_url" {
  description = "URL du registre ECR"
  value       = aws_ecr_repository.main.repository_url
}

output "app_url" {
  description = "URL HTTPS de l'application"
  value       = "https://cloudlab.noflowa.com"
}

output "nameservers" {
  description = "NS à configurer chez ton registrar pour noflowa.com"
  value       = aws_route53_zone.main.name_servers
}

output "ssh_command" {
  description = "Commande SSH pour se connecter"
  value       = "ssh -i ~/.ssh/cloud-lab-key.pem ec2-user@${aws_instance.web.public_ip}"
}
