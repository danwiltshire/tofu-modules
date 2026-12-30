output "oidc_provider_arn" {
  value       = aws_iam_openid_connect_provider.this.arn
  description = "ARN of the IAM OIDC provider."
}

output "oidc_provider_host" {
  value       = trimprefix(var.issuer_url, "https://")
  description = "Issuer host used in IAM trust-policy condition keys."
}

output "issuer_url" {
  value       = var.issuer_url
  description = "Registered Kubernetes service-account issuer URL."
}

output "discovery_object_key" {
  value       = aws_s3_object.discovery.key
  description = "S3 object key for the OIDC discovery document."
}
