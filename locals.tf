locals {
  resource_name_prefix = "${var.context.application}-${var.context.environment}-${var.context.component}"
  parent_domain        = join(".", slice(split(".", var.domain_name), 1, length(split(".", var.domain_name))))
}
