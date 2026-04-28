 module "datadog" {
   source = "../../../../../../templates/modules/aws/datadog/delegation_role"
   datadog_aws_integration_external_id = "8a74c049a9414e9b87398539edb017d3"
 }