variable "name" {
  type        = string
  description = "Name of the IAM Roles Anywhere trust anchor."
}

variable "enabled" {
  type        = bool
  description = "Whether the trust anchor is enabled, defaults to true."
  default     = true
}
