module "dd-api-key" {
  source = "../../../../../../templates/modules/aws/sm_secret"
  role_arn = element(
    tolist(data.aws_iam_roles.power-users.arns), 0
  )
  secrets = ["dd-api-key"]
}