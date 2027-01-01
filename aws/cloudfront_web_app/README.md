<!-- BEGINNING OF PRE-COMMIT-OPENTOFU DOCS HOOK -->
## Requirements

No requirements.

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | n/a |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_aws_s3_bucket"></a> [aws\_s3\_bucket](#module\_aws\_s3\_bucket) | git::https://github.com/danwiltshire/tofu-modules.git | aws/s3_bucket/v1.0.6 |

## Resources

| Name | Type |
| ---- | ---- |
| [aws_acm_certificate.dashboard](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/acm_certificate) | resource |
| [aws_acm_certificate_validation.dashboard](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/acm_certificate_validation) | resource |
| [aws_cloudfront_distribution.dashboard](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudfront_distribution) | resource |
| [aws_cloudfront_function.spa_router](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudfront_function) | resource |
| [aws_cloudfront_origin_access_control.dashboard](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudfront_origin_access_control) | resource |
| [aws_route53_record.certificate_validation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.dashboard](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_s3_bucket_policy.cloudfront](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_policy) | resource |
| [aws_cloudfront_cache_policy.caching_optimized](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/cloudfront_cache_policy) | data source |
| [aws_cloudfront_response_headers_policy.security](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/cloudfront_response_headers_policy) | data source |
| [aws_route53_zone.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/route53_zone) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_allowed_upload_extensions"></a> [allowed\_upload\_extensions](#input\_allowed\_upload\_extensions) | S3 object patterns that may be uploaded to the web application bucket. Bare extensions remain supported and are treated as wildcard extension patterns. | `list(string)` | <pre>[<br/>  "*.js",<br/>  "*.json",<br/>  "*.ico",<br/>  "*.svg",<br/>  "*.html",<br/>  "*.css"<br/>]</pre> | no |
| <a name="input_context"></a> [context](#input\_context) | The standard naming context used to derive deterministic resource names.<br/><br/>- application: The stable application identifier.<br/>- environment: The deployment environment identifier.<br/>- component: The stable workload or subsystem identifier.<br/>- location: The physical location and its kind of the workload.<br/>- repo\_url: The full repository URL. | <pre>object({<br/>    application = string<br/>    environment = string<br/>    component   = string<br/>    location = object({<br/>      kind = string<br/>      name = string<br/>    })<br/>    repo_url = string<br/>  })</pre> | n/a | yes |
| <a name="input_create_apex_records"></a> [create\_apex\_records](#input\_create\_apex\_records) | Whether to serve the hosted-zone apex through CloudFront and include it in the ACM certificate, alongside domain\_name. Defaults to false. | `bool` | `false` | no |
| <a name="input_domain_name"></a> [domain\_name](#input\_domain\_name) | The fully qualified domain name served by the CloudFront distribution. | `string` | n/a | yes |
| <a name="input_hosted_zone_name"></a> [hosted\_zone\_name](#input\_hosted\_zone\_name) | Optional Route 53 public hosted zone name for domain\_name. When unset, the zone is inferred by removing the first label from domain\_name. | `string` | `null` | no |
| <a name="input_spa_router_support"></a> [spa\_router\_support](#input\_spa\_router\_support) | Whether to create and associate a CloudFront viewer-request function for SPA route rewrites. | `bool` | `false` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_bucket_name"></a> [bucket\_name](#output\_bucket\_name) | n/a |
| <a name="output_distribution_id"></a> [distribution\_id](#output\_distribution\_id) | n/a |
<!-- END OF PRE-COMMIT-OPENTOFU DOCS HOOK -->
