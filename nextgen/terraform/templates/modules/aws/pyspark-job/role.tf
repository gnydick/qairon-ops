resource "aws_iam_role" "job_role" {
  name_prefix        = format("%s-", var.job_name)
  path = format("/stack/%s/", var.jobset_name)
  assume_role_policy = data.aws_iam_policy_document.job-role-assume-policy.json
}

resource "aws_iam_role_policy_attachment" "job_role_policy_attachment" {
  policy_arn = aws_iam_policy.role-policy.arn
  role       = aws_iam_role.job_role.name
}

resource "aws_iam_policy" "role-policy" {
  policy      = data.aws_iam_policy_document.job_role_policy_doc.json
  name_prefix = format("%s-%s-", var.jobset_name, var.job_name)
}
resource "aws_iam_role_policy_attachment" "aws-defined-glue-policy" {
  policy_arn = "arn:aws:iam::aws:policy/service-role/AwsGlueSessionUserRestrictedServiceRole"
  role       = aws_iam_role.job_role.name
}



resource "aws_iam_policy" "same-as-proxy" {
  policy = data.aws_iam_policy_document.proxy-role-policy.json
  name_prefix = format("%s-same-as-proxy-", var.job_name)
}


resource "aws_iam_role_policy_attachment" "proxy-role-attach" {

  policy_arn = aws_iam_policy.same-as-proxy.arn
  role       = aws_iam_role.job_role.name
}
