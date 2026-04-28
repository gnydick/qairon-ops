module "stack" {
  source      = "../../../../../../../../../templates/patterns/glue_jobset"
  account_id  = data.aws_caller_identity.core-lib.account_id
  jobset_name = "room-recommender"
  region      = var.region
}


resource "aws_iam_role" "glue_proxy_role" {
  assume_role_policy = data.aws_iam_policy_document.proxy-role-trust-policy.json
  name               = format("GlueProxyPowerUser-%s", module.stack.stack_name)
}


resource "aws_iam_policy" "proxy-assume-role-policy" {
  name_prefix = "proxy_assume_role"
  policy      = data.aws_iam_policy_document.proxy-role-policy.json
}
resource "aws_iam_role_policy_attachment" "proxy-policy-attach" {
  policy_arn = aws_iam_policy.proxy-assume-role-policy.arn
  role       = aws_iam_role.glue_proxy_role.name
}
resource "aws_iam_role_policy_attachment" "aws-defined-glue-policy" {
  policy_arn = "arn:aws:iam::aws:policy/AwsGlueSessionUserRestrictedPolicy"
  role       = aws_iam_role.glue_proxy_role.name
}
