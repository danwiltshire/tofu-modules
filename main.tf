data "aws_secretsmanager_secret_version" "trust_anchor_certificate" {
  secret_id = "/pki/iam-roles-anywhere/trust-anchor/${var.name}/certificate"
}

data "aws_secretsmanager_secret" "trust_anchor_private_key" {
  name = "/pki/iam-roles-anywhere/trust-anchor/${var.name}/private-key"
}

resource "aws_rolesanywhere_trust_anchor" "this" {
  name    = var.name
  enabled = var.enabled

  source {
    source_type = "CERTIFICATE_BUNDLE"
    source_data {
      x509_certificate_data = data.aws_secretsmanager_secret_version.trust_anchor_certificate.secret_string
    }
  }
}

resource "aws_ssm_parameter" "trust_anchor_arn" {
  # checkov:skip=CKV2_AWS_34: Encryption not required on non-sensitive value
  name  = "/pki/iam-roles-anywhere/trust-anchor/${var.name}/arn"
  type  = "String"
  value = aws_rolesanywhere_trust_anchor.this.arn
}
