data "aws_iam_policy_document" "sa-assume-role-policy" {
  source_policy_documents = var.source_policy_documents

  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    effect  = "Allow"

    condition {
      test     = "StringEquals"
      variable = "${var.cluster_oidc_provider}:sub"
      values   = [var.sa]
    }

    principals {
      identifiers = [var.cluster_oidc_provider_arn]
      type        = "Federated"
    }
  }

  dynamic "statement" {
    for_each = var.roles_to_trust
    content {
      actions = [
        "sts:AssumeRole"]
      effect = "Allow"


      principals {
        identifiers = [statement.key]
        type = "AWS"
      }
    }
  }
}

resource "aws_iam_role" "sa" {
  assume_role_policy = data.aws_iam_policy_document.sa-assume-role-policy.json
  name_prefix               = var.role_name
  lifecycle {
    create_before_destroy = false
  }
  max_session_duration = var.max_session_duration
}


