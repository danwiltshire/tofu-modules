module "aws_s3_bucket" {
  #checkov:skip=CKV_TF_1:Internal module
  source = "git::https://github.com/danwiltshire/tofu-modules.git?ref=aws/s3_bucket/v1.0.6"

  context = merge(var.context, {
    resource_purpose = "storage"
  })
}


resource "aws_acm_certificate" "dashboard" {
  region      = "us-east-1"
  domain_name = var.domain_name
  subject_alternative_names = [
    for domain_name in local.domain_names :
    domain_name if domain_name != var.domain_name
  ]
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_route53_record" "certificate_validation" {
  for_each = {
    for option in aws_acm_certificate.dashboard.domain_validation_options : option.domain_name => {
      name   = option.resource_record_name
      record = option.resource_record_value
      type   = option.resource_record_type
    }
  }

  zone_id = data.aws_route53_zone.this.zone_id
  name    = each.value.name
  type    = each.value.type
  records = [each.value.record]
  ttl     = 60
}

resource "aws_acm_certificate_validation" "dashboard" {
  region                  = "us-east-1"
  certificate_arn         = aws_acm_certificate.dashboard.arn
  validation_record_fqdns = [for record in aws_route53_record.certificate_validation : record.fqdn]
}

resource "aws_cloudfront_origin_access_control" "dashboard" {
  name                              = "${local.resource_name_prefix}-s3"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_function" "spa_router" {
  name    = "${local.resource_name_prefix}-spa-router"
  runtime = "cloudfront-js-2.0"
  publish = true
  code    = file("${path.module}/spa-router.js")

  lifecycle {
    enabled = var.spa_router_support
  }
}

resource "aws_cloudfront_distribution" "dashboard" {
  #checkov:skip=CKV_AWS_86:Not using logging (yet)
  #checkov:skip=CKV_AWS_68:Not using WAF (yet)
  #checkov:skip=CKV2_AWS_47:Not using WAF (yet)
  #checkov:skip=CKV_AWS_310:Don't need origin failover
  #checkov:skip=CKV_AWS_374:Don't need georestriction
  enabled             = true
  is_ipv6_enabled     = true
  comment             = local.resource_name_prefix
  default_root_object = "index.html"
  price_class         = "PriceClass_100"
  http_version        = "http2and3"
  aliases             = local.domain_names

  origin {
    domain_name              = module.aws_s3_bucket.bucket_regional_domain_name
    origin_access_control_id = aws_cloudfront_origin_access_control.dashboard.id
    origin_id                = "${local.resource_name_prefix}-origin"
  }

  default_cache_behavior {
    allowed_methods            = ["GET", "HEAD"]
    cached_methods             = ["GET", "HEAD"]
    cache_policy_id            = data.aws_cloudfront_cache_policy.caching_optimized.id
    response_headers_policy_id = data.aws_cloudfront_response_headers_policy.security.id
    target_origin_id           = "${local.resource_name_prefix}-origin"
    viewer_protocol_policy     = "redirect-to-https"
    compress                   = true

    dynamic "function_association" {
      for_each = var.spa_router_support ? [1] : []

      content {
        event_type   = "viewer-request"
        function_arn = aws_cloudfront_function.spa_router.arn
      }
    }
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    acm_certificate_arn      = aws_acm_certificate_validation.dashboard.certificate_arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2025"
  }
}

resource "aws_s3_bucket_policy" "cloudfront" {
  bucket = module.aws_s3_bucket.name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = { Service = "cloudfront.amazonaws.com" }
        Action    = "s3:GetObject"
        Resource  = "${module.aws_s3_bucket.arn}/*"
        Condition = {
          StringEquals = { "AWS:SourceArn" = aws_cloudfront_distribution.dashboard.arn }
        }
      },
      {
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:PutObject"
        NotResource = [
          for pattern in local.allowed_upload_patterns :
          "${module.aws_s3_bucket.arn}/${pattern}"
        ]
      }
    ]
  })
}

resource "aws_route53_record" "dashboard" {
  for_each = {
    for record in flatten([
      for domain_name in local.domain_names : [
        for type in ["A", "AAAA"] : {
          key         = domain_name == var.domain_name ? type : "${domain_name}-${type}"
          domain_name = domain_name
          type        = type
        }
      ]
    ]) : record.key => record
  }

  zone_id = data.aws_route53_zone.this.zone_id
  name    = each.value.domain_name
  type    = each.value.type

  alias {
    name                   = aws_cloudfront_distribution.dashboard.domain_name
    zone_id                = aws_cloudfront_distribution.dashboard.hosted_zone_id
    evaluate_target_health = false
  }
}
