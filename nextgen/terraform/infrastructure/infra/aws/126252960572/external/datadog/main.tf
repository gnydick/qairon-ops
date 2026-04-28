module "delegation_role" {
  source = "../../../../../../templates/modules/aws/datadog/delegation_role"
  datadog_aws_integration_external_id = var.datadog_aws_integration_external_id
}