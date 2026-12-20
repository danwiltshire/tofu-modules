# IAM Roles Anywhere modules

Two OpenTofu modules for a single-tier IAM Roles Anywhere PKI:

| Module                       | Purpose                                                                                                                         |
| ---------------------------- | ------------------------------------------------------------------------------------------------------------------------------- |
| `rolesanywhere_trust_anchor` | Creates a Roles Anywhere trust anchor from a root CA certificate held in Secrets Manager.                                       |
| `rolesanywhere_iam_role`     | Issues a workload key and certificate signed by that CA, and creates the IAM role and Roles Anywhere profile the workload uses. |

The modules do not create the root CA, and they do not deliver credentials to
workloads. You supply the CA, and you distribute the issued key and
certificate however you choose.

## Architecture

```text
Root CA key + certificate (Secrets Manager, supplied by you)
        |  trust anchor module reads the certificate
        |  workload module signs with the key
        v
Trust anchor            Workload key + certificate (Secrets Manager)
        |                         |
        +---- IAM role trusts anchor + certificate CN ----+
                                  v
                    Roles Anywhere profile -> IAM role
```

- One self-signed root CA signs workload certificates directly; there are no
  intermediates.
- The CA certificate is the trust anchor. Each workload has its own key,
  certificate, IAM role and profile.
- The IAM role trusts `rolesanywhere.amazonaws.com` for `sts:AssumeRole`,
  `sts:SetSourceIdentity` and `sts:TagSession`, restricted to the trust anchor
  ARN and to the certificate subject CN (`aws:PrincipalTag/x509Subject/CN`).

## Requirements

- OpenTofu with support for ephemeral resources and write-only arguments.
- Providers: `hashicorp/aws` (tested with 6.75.0) and `hashicorp/tls`
  (tested with 4.4.0). The workload module declares both in its
  `required_providers`; the caller configures and pins the versions.
- A root CA stored as two Secrets Manager secrets (see below). The CA
  certificate must be an X.509 CA certificate (`CA:TRUE`, `keyCertSign`) with a
  signature algorithm accepted by Roles Anywhere. The CA private key must be an
  unencrypted PEM key, as the TLS provider requires.

## Prerequisites: CA secrets

Create these secrets before applying. The trust anchor name is the `name`
input of the trust anchor module.

```text
/pki/iam-roles-anywhere/trust-anchor/<name>/certificate   # CA certificate (PEM)
/pki/iam-roles-anywhere/trust-anchor/<name>/private-key   # CA private key (PEM)
```

## Usage

```hcl
module "trust_anchor" {
  source = "github.com/danwiltshire/tofu-modules//aws/rolesanywhere_trust_anchor"

  name = "my-trust-anchor"
}

module "workload" {
  source = "github.com/danwiltshire/tofu-modules//aws/rolesanywhere_iam_role"

  context = {
    application = "my-app"
    environment = "prod"
    component   = "collector"
    repo_url    = "https://github.com/example/my-app"
  }

  trust_anchor = {
    arn                    = module.trust_anchor.trust_anchor_arn
    certificate_secret_arn = module.trust_anchor.certificate_secret_arn
    private_key_secret_arn = module.trust_anchor.private_key_secret_arn
  }

  additional_policy_documents = [data.aws_iam_policy_document.workload.json]
}
```

## Module: `rolesanywhere_trust_anchor`

Reads the CA certificate secret and creates a `CERTIFICATE_BUNDLE` trust anchor
from it. Also resolves the CA private-key secret so the ARN can be passed to the
workload module. The private key value is not read by this module.

The module also writes the trust anchor ARN to the SSM parameter
`/pki/iam-roles-anywhere/trust-anchor/<name>/arn`.

## Module: `rolesanywhere_iam_role`

Per workload, the module:

1. Generates an RSA 4096 private key ephemerally and writes it to a Secrets
   Manager secret using a write-only argument, so the key is not stored in state.
2. Creates a certificate request with subject CN
   `<application>.<environment>.<component>`.
3. Signs the request with the CA (read ephemerally and passed through a
   write-only argument). The certificate is valid for 90 days (2160 hours),
   is renewed from 7 days before expiry, and has `digital_signature` and
   `client_auth` key usages.
4. Writes the certificate to a second Secrets Manager secret.
5. Creates an IAM role with the trust policy above, an IAM policy built from
   `additional_policy_documents`, and a Roles Anywhere profile for the role.
6. Writes the role and profile ARNs to SSM parameters.

Resource names are derived from `context`: secrets use
`/<application>/<environment>/iam-roles-anywhere/<component>/{private-key,certificate}`
and the role and policy use the path
`/rolesanywhere/<application>/<environment>/`.

Secrets are created with `recovery_window_in_days = 0`, so destroying or
replacing them deletes all versions immediately. Names may not be reusable
straight away because AWS deletes secrets asynchronously.

### Rotation

`rotation_version` is the only input that generates a new workload private
key. It drives the write-only version of the key secret, the certificate
request and the CA signing input, and a `terraform_data` resource replaces the
request and certificate when it changes. The key and certificate therefore
always change together.

- Increment `rotation_version` to rotate the workload key and certificate.
  Commit the value; lowering it also triggers a rotation.
- Do not use `-replace` on individual resources (key secret, request or
  certificate). That can leave a key and certificate that do not match, which
  fails with `AccessDeniedException: Invalid signature`.
- Applying within 7 days of expiry reissues the certificate from the existing
  key without a version change.
- Rotation does not revoke the previous certificate.

### CA replacement

The signed certificate depends on the CA certificate. When the CA certificate
secret changes, the next apply re-signs each workload certificate with the new
CA, keeping the same workload key. Update the CA secrets first, then apply
once so the trust anchor and workload certificates move together. Increment
`rotation_version` as well only if workload keys may be exposed.

Replacing the CA stops certificates signed by the old CA from authenticating
once the trust anchor is updated. Workloads must obtain the new certificate
before they can authenticate again.

## Security notes

- Only the CA can issue certificates for a given identity. The role trusts the
  certificate CN, not a specific key or serial, so restrict access to the CA
  private key and to the OpenTofu runner.
- The CA and workload private keys are ephemeral and passed to write-only
  arguments, so they are not persisted in state or plans. They are still
  decrypted in the runner and provider memory during apply. State does contain
  certificates, secret names and ARNs. State written by earlier configurations
  that did not use write-only arguments may contain keys; restrict access to
  state history and backups.
- There is no CRL and no certificate revocation. Replacing a certificate does
  not revoke it. To stop an old certificate, replace the CA, change the role
  trust, or disable the trust anchor (which affects every workload using it).
  Temporary credentials already issued remain valid until they expire unless
  revoked separately.
- Key and certificate secrets are updated separately, so a failed or
  in-progress apply can briefly leave mismatched `AWSCURRENT` versions.
  Re-apply to correct it before consuming the secrets.
- Limit read access to private-key secrets to the identities that need them.
- Roles Anywhere requires workload certificates to be end-entity (non-CA)
  X.509v3 certificates; each workload's `context` must produce a unique CN
  within a trust anchor.

## Troubleshooting

`403 AccessDeniedException: Invalid signature` usually means the certificate
the workload presents does not match its private key, or was not issued by the
CA in the trust anchor. Check that the public keys match and that the
certificate chains to the current CA:

```bash
openssl x509 -in certificate.pem -pubkey -noout | sha256sum
openssl pkey -in private-key.pem -pubout | sha256sum   # must match the line above
openssl verify -CAfile ca.pem certificate.pem
```

If the keys differ, increment `rotation_version`, apply, and redeploy the new
key and certificate.

## References

- [IAM Roles Anywhere trust model and certificate requirements](https://docs.aws.amazon.com/rolesanywhere/latest/userguide/trust-model.html)
- [Revoke IAM role temporary credentials](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_roles_use_revoke-sessions.html)
- [TLS provider locally signed certificate](https://registry.terraform.io/providers/hashicorp/tls/latest/docs/resources/locally_signed_cert)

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
| [aws_rolesanywhere_trust_anchor.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/rolesanywhere_trust_anchor) | resource |
| [aws_ssm_parameter.trust_anchor_arn](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ssm_parameter) | resource |
| [aws_secretsmanager_secret.trust_anchor_private_key](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/secretsmanager_secret) | data source |
| [aws_secretsmanager_secret_version.trust_anchor_certificate](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/secretsmanager_secret_version) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_enabled"></a> [enabled](#input\_enabled) | Whether the trust anchor is enabled, defaults to true. | `bool` | `true` | no |
| <a name="input_name"></a> [name](#input\_name) | Name of the IAM Roles Anywhere trust anchor. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_certificate_secret_arn"></a> [certificate\_secret\_arn](#output\_certificate\_secret\_arn) | n/a |
| <a name="output_private_key_secret_arn"></a> [private\_key\_secret\_arn](#output\_private\_key\_secret\_arn) | n/a |
| <a name="output_trust_anchor_arn"></a> [trust\_anchor\_arn](#output\_trust\_anchor\_arn) | n/a |
<!-- END OF PRE-COMMIT-OPENTOFU DOCS HOOK -->
