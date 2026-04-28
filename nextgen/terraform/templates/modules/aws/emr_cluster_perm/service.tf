




data "aws_iam_policy_document" "assume_role_emr" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["elasticmapreduce.amazonaws.com", "application-autoscaling.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}


resource "aws_iam_role" "emr" {
  name_prefix          = "emr-service-"
  assume_role_policy   = data.aws_iam_policy_document.assume_role_emr.json
  permissions_boundary = var.emr_role_permissions_boundary
  tags = var.tags
}

# https://docs.aws.amazon.com/emr/latest/ManagementGuide/emr-iam-roles.html
resource "aws_iam_role_policy_attachment" "emr" {
  role       = aws_iam_role.emr.name
  policy_arn = "arn:${data.aws_partition.current.id}:iam::aws:policy/service-role/AmazonElasticMapReduceRole"
}

