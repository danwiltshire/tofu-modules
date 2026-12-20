variable "context" {
  type = object({
    application = string
    environment = string
    component   = string
    repo_url    = string
  })

  description = <<-EOT
    The standard naming context used to derive deterministic resource names.

    - application: The stable application identifier.
    - environment: The deployment environment identifier.
    - component: The stable workload or subsystem identifier.
    - repo_url: The full repository URL.
  EOT
}

variable "trust_anchor" {
  type = object({
    arn                    = string
    certificate_secret_arn = string
    private_key_secret_arn = string
  })

  description = <<-EOT
    IAM Roles Anywhere trust anchor configuration.

    - arn: The trust anchor ARN.
    - certificate_secret_arn: ARN of the Secrets Manager secret containing the trust anchor CA public key.
    - private_key_secret_arn: ARN of the Secrets Manager secret containing the trust anchor CA private key.
  EOT
}

variable "additional_policy_documents" {
  type        = list(string)
  default     = []
  description = "Additional IAM Policy Documents to attach to the IAM Role."
}

variable "rotation_version" {
  type        = number
  default     = 1
  description = "Bump to reissue the workload private key and certificate (e.g. after a CA change)."
}
