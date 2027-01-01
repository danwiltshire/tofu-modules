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

variable "policy_documents" {
  type        = list(string)
  default     = []
  description = "IAM policy documents granting permissions to the workload IAM role."
}

variable "oidc_idp_name" {
  type        = string
  description = "Hostname of the IAM OIDC identity provider used by the Kubernetes cluster, without the https:// prefix."
}

variable "namespace" {
  type        = string
  description = "Permitted Kubernetes namespace."
}

variable "service_account_name" {
  type        = string
  description = "Permitted Kubernetes ServiceAccount name."
}
