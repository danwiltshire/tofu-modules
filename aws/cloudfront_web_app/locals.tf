locals {
  resource_name_prefix = "${var.context.application}-${var.context.environment}-${var.context.component}"
  hosted_zone_name     = coalesce(var.hosted_zone_name, join(".", slice(split(".", var.domain_name), 1, length(split(".", var.domain_name)))))
}
