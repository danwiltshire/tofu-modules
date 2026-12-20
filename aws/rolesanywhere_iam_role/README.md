<!-- BEGINNING OF PRE-COMMIT-OPENTOFU DOCS HOOK -->
## Requirements

No requirements.

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | n/a |
| <a name="provider_terraform"></a> [terraform](#provider\_terraform) | n/a |
| <a name="provider_tls"></a> [tls](#provider\_tls) | n/a |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_iam_policy.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_role.workload](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy_attachment.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_rolesanywhere_profile.workload](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/rolesanywhere_profile) | resource |
| [aws_secretsmanager_secret.certificate](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret) | resource |
| [aws_secretsmanager_secret.private_key](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret) | resource |
| [aws_secretsmanager_secret_version.certificate](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret_version) | resource |
| [aws_secretsmanager_secret_version.workload_private_key](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret_version) | resource |
| [aws_ssm_parameter.profile_arn](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ssm_parameter) | resource |
| [aws_ssm_parameter.role_arn](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ssm_parameter) | resource |
| [terraform_data.rotation](https://registry.terraform.io/providers/hashicorp/terraform/latest/docs/resources/data) | resource |
| [tls_cert_request.workload](https://registry.terraform.io/providers/hashicorp/tls/latest/docs/resources/cert_request) | resource |
| [tls_locally_signed_cert.workload](https://registry.terraform.io/providers/hashicorp/tls/latest/docs/resources/locally_signed_cert) | resource |
| [aws_iam_policy_document.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_secretsmanager_secret_version.trust_anchor_certificate](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/secretsmanager_secret_version) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_additional_policy_documents"></a> [additional\_policy\_documents](#input\_additional\_policy\_documents) | Additional IAM Policy Documents to attach to the IAM Role. | `list(string)` | `[]` | no |
| <a name="input_context"></a> [context](#input\_context) | The standard naming context used to derive deterministic resource names.<br/><br/>- application: The stable application identifier.<br/>- environment: The deployment environment identifier.<br/>- component: The stable workload or subsystem identifier.<br/>- repo\_url: The full repository URL. | <pre>object({<br/>    application = string<br/>    environment = string<br/>    component   = string<br/>    repo_url    = string<br/>  })</pre> | n/a | yes |
| <a name="input_rotation_version"></a> [rotation\_version](#input\_rotation\_version) | Bump to reissue the workload private key and certificate (e.g. after a CA change). | `number` | `1` | no |
| <a name="input_trust_anchor"></a> [trust\_anchor](#input\_trust\_anchor) | IAM Roles Anywhere trust anchor configuration.<br/><br/>- arn: The trust anchor ARN.<br/>- certificate\_secret\_arn: ARN of the Secrets Manager secret containing the trust anchor CA public key.<br/>- private\_key\_secret\_arn: ARN of the Secrets Manager secret containing the trust anchor CA private key. | <pre>object({<br/>    arn                    = string<br/>    certificate_secret_arn = string<br/>    private_key_secret_arn = string<br/>  })</pre> | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_certificate_secret_arn"></a> [certificate\_secret\_arn](#output\_certificate\_secret\_arn) | ARN of the Secrets Manager secret holding the workload certificate. |
| <a name="output_private_key_secret_arn"></a> [private\_key\_secret\_arn](#output\_private\_key\_secret\_arn) | ARN of the Secrets Manager secret holding the workload private key. |
| <a name="output_profile_arn"></a> [profile\_arn](#output\_profile\_arn) | ARN of the Roles Anywhere profile. |
| <a name="output_role_arn"></a> [role\_arn](#output\_role\_arn) | ARN of the workload IAM role. |
<!-- END OF PRE-COMMIT-OPENTOFU DOCS HOOK -->
