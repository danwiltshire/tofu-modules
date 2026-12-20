output "role_arn" {
  description = "ARN of the workload IAM role."
  value       = aws_iam_role.workload.arn
}

output "profile_arn" {
  description = "ARN of the Roles Anywhere profile."
  value       = aws_rolesanywhere_profile.workload.arn
}

output "certificate_secret_arn" {
  description = "ARN of the Secrets Manager secret holding the workload certificate."
  value       = aws_secretsmanager_secret.certificate.arn
}

output "private_key_secret_arn" {
  description = "ARN of the Secrets Manager secret holding the workload private key."
  value       = aws_secretsmanager_secret.private_key.arn
}
