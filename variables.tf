variable "context" {
  type = object({
    application = string
    environment = string
    component   = string
    location = object({
      kind = string
      name = string
    })
    repo_url = string
  })

  description = <<-EOT
    The standard naming context used to derive deterministic resource names.

    - application: The stable application identifier.
    - environment: The deployment environment identifier.
    - component: The stable workload or subsystem identifier.
    - location: The physical location and its kind of the workload.
    - repo_url: The full repository URL.
  EOT

  validation {
    condition     = contains(["region", "datacenter", "saas"], var.context.location.kind)
    error_message = "context.location.kind must be either \"region\" or \"datacenter\" or \"saas\"."
  }
}

variable "domain_name" {
  type        = string
  description = "The fully qualified domain name served by the CloudFront distribution."
}

variable "hosted_zone_name" {
  type        = string
  default     = null
  description = "Optional Route 53 public hosted zone name for domain_name. When unset, the zone is inferred by removing the first label from domain_name."
}

variable "allowed_upload_extensions" {
  type        = list(string)
  default     = ["js", "json", "ico", "svg", "html", "css"]
  description = "File extensions that may be uploaded to the web application bucket."

  validation {
    condition = length(var.allowed_upload_extensions) > 0 && alltrue([
      for extension in var.allowed_upload_extensions :
      can(regex("^[[:alnum:]]+$", extension))
    ])
    error_message = "allowed_upload_extensions must contain at least one alphanumeric extension without a leading dot."
  }
}

variable "spa_router_support" {
  type        = bool
  default     = false
  description = "Whether to create and associate a CloudFront viewer-request function for SPA route rewrites."
}
