<!-- BEGINNING OF PRE-COMMIT-OPENTOFU DOCS HOOK -->
## Requirements

No requirements.

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | n/a |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_iam_openid_connect_provider.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_openid_connect_provider) | resource |
| [aws_s3_object.discovery](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_object) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_bucket_name"></a> [bucket\_name](#input\_bucket\_name) | S3 bucket hosting the OIDC discovery document and JWKS. | `string` | n/a | yes |
| <a name="input_issuer_url"></a> [issuer\_url](#input\_issuer\_url) | Public HTTPS issuer URL for the Kubernetes cluster. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_discovery_object_key"></a> [discovery\_object\_key](#output\_discovery\_object\_key) | S3 object key for the OIDC discovery document. |
| <a name="output_issuer_url"></a> [issuer\_url](#output\_issuer\_url) | Registered Kubernetes service-account issuer URL. |
| <a name="output_oidc_provider_arn"></a> [oidc\_provider\_arn](#output\_oidc\_provider\_arn) | ARN of the IAM OIDC provider. |
| <a name="output_oidc_provider_host"></a> [oidc\_provider\_host](#output\_oidc\_provider\_host) | Issuer host used in IAM trust-policy condition keys. |
<!-- END OF PRE-COMMIT-OPENTOFU DOCS HOOK -->
