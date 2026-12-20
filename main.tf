resource "terraform_data" "rotation" {
  input = var.rotation_version
}

resource "aws_secretsmanager_secret" "private_key" {
  # checkov:skip=CKV_AWS_149: Don't want KMS
  # checkov:skip=CKV2_AWS_57: Don't want rotation
  name                    = "/${var.context.application}/${var.context.environment}/iam-roles-anywhere/${var.context.component}/private-key"
  recovery_window_in_days = 0
}

resource "aws_secretsmanager_secret" "certificate" {
  # checkov:skip=CKV_AWS_149: Don't want KMS
  # checkov:skip=CKV2_AWS_57: Don't want rotation
  name                    = "/${var.context.application}/${var.context.environment}/iam-roles-anywhere/${var.context.component}/certificate"
  recovery_window_in_days = 0
}

ephemeral "tls_private_key" "workload" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# Write the issued certificate private key to Secrets Manager
resource "aws_secretsmanager_secret_version" "workload_private_key" {
  secret_id                = aws_secretsmanager_secret.private_key.id
  secret_string_wo         = ephemeral.tls_private_key.workload.private_key_pem
  secret_string_wo_version = var.rotation_version
  version_stages           = ["AWSCURRENT"]
}

ephemeral "aws_secretsmanager_secret_version" "trust_anchor_private_key" {
  secret_id = var.trust_anchor.private_key_secret_arn
}

resource "tls_cert_request" "workload" {
  private_key_pem_wo         = ephemeral.tls_private_key.workload.private_key_pem
  private_key_pem_wo_version = var.rotation_version

  subject {
    common_name = "${var.context.application}.${var.context.environment}.${var.context.component}"
  }

  lifecycle {
    replace_triggered_by = [terraform_data.rotation]
  }
}

data "aws_secretsmanager_secret_version" "trust_anchor_certificate" {
  secret_id = var.trust_anchor.certificate_secret_arn
}

resource "tls_locally_signed_cert" "workload" {
  cert_request_pem              = tls_cert_request.workload.cert_request_pem
  ca_cert_pem                   = data.aws_secretsmanager_secret_version.trust_anchor_certificate.secret_string
  ca_private_key_pem_wo         = ephemeral.aws_secretsmanager_secret_version.trust_anchor_private_key.secret_string
  ca_private_key_pem_wo_version = var.rotation_version
  validity_period_hours         = 2160
  early_renewal_hours           = 168
  allowed_uses                  = ["digital_signature", "client_auth"]

  lifecycle {
    replace_triggered_by = [terraform_data.rotation]
  }
}

resource "aws_secretsmanager_secret_version" "certificate" {
  secret_id     = aws_secretsmanager_secret.certificate.id
  secret_string = tls_locally_signed_cert.workload.cert_pem
}

resource "aws_iam_role" "workload" {
  name = var.context.component
  path = "/rolesanywhere/${var.context.application}/${var.context.environment}/"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "rolesanywhere.amazonaws.com"
      }
      Action = [
        "sts:AssumeRole",
        "sts:SetSourceIdentity",
        "sts:TagSession",
      ]
      Condition = {
        ArnEquals = {
          "aws:SourceArn" = var.trust_anchor.arn
        }
        StringEquals = {
          "aws:PrincipalTag/x509Subject/CN" = tls_cert_request.workload.subject[0].common_name
        }
      }
    }]
  })
}

data "aws_iam_policy_document" "this" {
  source_policy_documents = var.additional_policy_documents
}

resource "aws_iam_policy" "this" {
  name = "${var.context.component}-policy"
  path = "/rolesanywhere/${var.context.application}/${var.context.environment}/"

  policy = data.aws_iam_policy_document.this.json
}

resource "aws_iam_role_policy_attachment" "this" {
  role       = aws_iam_role.workload.name
  policy_arn = aws_iam_policy.this.arn
}

resource "aws_rolesanywhere_profile" "workload" {
  name      = "${var.context.application}-${var.context.environment}-${var.context.component}"
  enabled   = true
  role_arns = [aws_iam_role.workload.arn]
}

resource "aws_ssm_parameter" "profile_arn" {
  # checkov:skip=CKV2_AWS_34: Encryption not required on non-sensitive value
  type  = "String"
  name  = "/${var.context.application}/${var.context.environment}/iam-roles-anywhere/${var.context.component}/profile-arn"
  value = aws_rolesanywhere_profile.workload.arn
}

resource "aws_ssm_parameter" "role_arn" {
  # checkov:skip=CKV2_AWS_34: Encryption not required on non-sensitive value
  type  = "String"
  name  = "/${var.context.application}/${var.context.environment}/iam-roles-anywhere/${var.context.component}/role-arn"
  value = aws_iam_role.workload.arn
}