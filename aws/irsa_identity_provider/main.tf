locals {
  issuer_url = var.issuer_url
  discovery_object = jsonencode({
    issuer                                = local.issuer_url
    jwks_uri                              = "${local.issuer_url}/openid/v1/jwks"
    response_types_supported              = ["id_token"]
    subject_types_supported               = ["public"]
    id_token_signing_alg_values_supported = ["RS256"]
  })
}

resource "aws_iam_openid_connect_provider" "this" {
  url            = var.issuer_url
  client_id_list = ["sts.amazonaws.com"]
}

resource "aws_s3_object" "discovery" {
  bucket       = var.bucket_name
  key          = ".well-known/openid-configuration"
  content      = local.discovery_object
  content_type = "application/json"
}
