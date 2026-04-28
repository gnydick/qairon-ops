# role for hadoop instances, additional roles can be created and assumed for accessing hdfs that is stored in s3
data "aws_iam_policy_document" "assume_role_ec2" {

  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "ec2" {
  name_prefix          = "emr-ec2-role-"
  assume_role_policy   = data.aws_iam_policy_document.assume_role_ec2.json
  permissions_boundary = var.ec2_role_permissions_boundary
  tags = var.tags
}

data "aws_iam_policy_document" "kms-policy-doc" {
  statement {
    actions = [
      "kms:GenerateDataKey"
    ]
    resources = [
      "*"
    ]
  }
}

resource "aws_iam_policy" "kms-capabilities" {
  name_prefix = "KMSUsageForEMR-"
  policy = data.aws_iam_policy_document.kms-policy-doc.json
  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "kms-policy-att" {
  policy_arn = aws_iam_policy.kms-capabilities.arn
  role       = aws_iam_role.ec2.name
}

resource "aws_iam_role_policy_attachment" "ec2" {
  role       = aws_iam_role.ec2.name
  policy_arn = "arn:${data.aws_partition.current.id}:iam::aws:policy/service-role/AmazonElasticMapReduceforEC2Role"
}

/*
Allows SSH logins to EMR instances via SSM agent.
https://aws.amazon.com/blogs/big-data/securing-access-to-emr-clusters-using-aws-systems-manager/
*/
resource "aws_iam_role_policy_attachment" "emr_ssm_access" {
  role       = aws_iam_role.ec2.name
  policy_arn = "arn:${data.aws_partition.current.id}:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ec2" {
  name = aws_iam_role.ec2.name
  role = aws_iam_role.ec2.name
  tags = var.tags
}

/*
Allows additional actions for dynamically scaling environments. Required only for clusters that use automatic scaling in Amazon EMR.
This role is required for all clusters.
https://docs.aws.amazon.com/emr/latest/ManagementGuide/emr-iam-roles.html
*/

resource "aws_iam_role" "ec2_autoscaling" {
  name_prefix          = "auto-scale-emr-"
  assume_role_policy   = data.aws_iam_policy_document.assume_role_emr.json
  permissions_boundary = var.ec2_autoscaling_role_permissions_boundary
  tags = var.tags
}

# https://docs.aws.amazon.com/emr/latest/ManagementGuide/emr-iam-roles.html
resource "aws_iam_role_policy_attachment" "ec2_autoscaling" {
  role       = aws_iam_role.ec2_autoscaling.name
  policy_arn = "arn:${data.aws_partition.current.id}:iam::aws:policy/service-role/AmazonElasticMapReduceforAutoScalingRole"
}

