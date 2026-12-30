data "aws_iam_openid_connect_provider" "idp" {
  url = "https://${var.oidc_idp_name}"
}

data "aws_iam_policy_document" "trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    effect  = "Allow"

    principals {
      type        = "Federated"
      identifiers = [data.aws_iam_openid_connect_provider.idp.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${var.oidc_idp_name}:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringLike"
      variable = "${var.oidc_idp_name}:sub"
      values = [
        "system:serviceaccount:${var.namespace}:${local.service_account_name}"
      ]
    }
  }
}

resource "aws_iam_role" "this" {
  name               = var.context.component
  path               = "/irsa/${var.context.location.kind}/${var.context.location.name}/"
  assume_role_policy = data.aws_iam_policy_document.trust.json
}

data "aws_iam_policy_document" "permissions" {
  count = length(var.policy_documents) > 0 ? 1 : 0

  source_policy_documents = var.policy_documents
}

resource "aws_iam_role_policy" "this" {
  count = length(var.policy_documents) > 0 ? 1 : 0

  name   = "permissions"
  role   = aws_iam_role.this.id
  policy = data.aws_iam_policy_document.permissions[0].json
}

resource "kubernetes_service_account_v1" "this" {
  metadata {
    name      = local.service_account_name
    namespace = var.namespace

    annotations = {
      "eks.amazonaws.com/role-arn" = aws_iam_role.this.arn
    }
  }
}
