variable "issuer_url" {
  type        = string
  description = "Public HTTPS issuer URL for the Kubernetes cluster."

  validation {
    condition     = can(regex("^https://[^/]+$", var.issuer_url))
    error_message = "issuer_url must be an HTTPS URL without a path or trailing slash."
  }
}

variable "bucket_name" {
  type        = string
  description = "S3 bucket hosting the OIDC discovery document and JWKS."
}
