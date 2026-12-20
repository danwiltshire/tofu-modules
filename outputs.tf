output "certificate_secret_arn" {
  value = data.aws_secretsmanager_secret_version.trust_anchor_certificate.secret_arn
}

output "private_key_secret_arn" {
  value = data.aws_secretsmanager_secret.trust_anchor_private_key.arn
}

output "trust_anchor_arn" {
  value = aws_rolesanywhere_trust_anchor.this.arn
}
