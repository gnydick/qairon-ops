module "vpcs" {
  for_each                   = var.vpc_configs
  source                     = "./vpc"
  vpc_config                 = var.vpc_configs[each.key]
  global_maps                = local.global_maps
  global_strings             = local.global_strings
  eks_configs                = local.eks_configs
  nodegroup_configs          = var.nodegroup_configs
  azs                        = var.azs
  public_subnets             = var.public_subnets[each.key]
  private_subnets            = var.private_subnets[each.key]
  k8s_tags                   = var.k8s_tags[each.key]
  subnet_mapping             = var.subnet_mapping
  vpc_admin_secrets          = var.vpc_admin_secrets
  vpc_admin_role_arn         = var.vpc_admin_role_arn
  region                     = var.region
  additional_control_classes = var.additional_control_classes
  base                       = local.base
  environment                = var.environment
  paths                      = local.paths
}


resource "aws_iam_role" "eks_logs_upload" {
  name               = "eks_logs_upload_datadog_dev0"
  assume_role_policy = <<EOF
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "",
            "Effect": "Allow",
            "Principal": {
                "Service": "logs.us-west-2.amazonaws.com"
            },
            "Action": "sts:AssumeRole"
        }
    ]
}
EOF
}
resource "aws_iam_policy" "eks_logs_upload" {
  name        = "eks_logs_upload_datadog"
  path        = "/"
  description = "IAM policy for upload controll plane logs of EKS cluster dev0"
  policy      = <<EOF
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Action": [
                "firehose:PutRecord",
                "firehose:PutRecordBatch",
                "kinesis:PutRecord",
                "kinesis:PutRecordBatch"
            ],
            "Resource": [
                "${module.firehose_eks_control_plane_logs.stream_arn}"
            ],
            "Effect": "Allow"
        },
        {
            "Action": [
                "iam:PassRole"
            ],
            "Resource": [
                "${aws_iam_role.eks_logs_upload.arn}"
            ],
            "Effect": "Allow"
        }
    ]
}
EOF
}
resource "aws_iam_role_policy_attachment" "eks_logs_upload" {
  role       = aws_iam_role.eks_logs_upload.name
  policy_arn = aws_iam_policy.eks_logs_upload.arn
}

resource "aws_s3_bucket" "firehose_failed_records" {
  bucket = "${data.aws_caller_identity.core-lib.id}-firehose-failed-records.bucket"
}

module "firehose_eks_control_plane_logs" {
  source                    = "../../../../../../templates/modules/aws/firehose_datadog_stream"
  name                      = "EKSControlPlaneLogs"
  account_id                = data.aws_caller_identity.current.id
  dd_api_key                = module.vpcs["vpc0"].secrets["datadog_api_key"]
  failed_records_bucket_arn = aws_s3_bucket.firehose_failed_records.arn
  tags                      = merge(local.global_tags, { "delivery-method" : "firehose" })
}

resource "aws_cloudwatch_log_subscription_filter" "log-streamer" {
  destination_arn = module.firehose_eks_control_plane_logs.stream_arn
  filter_pattern  = ""
  log_group_name  = "/aws/eks/dev0/cluster"
  name            = "/aws/eks/dev0/cluster"
  role_arn        = aws_iam_role.eks_logs_upload.arn
}

