resource "aws_cloudformation_stack" "read-only-cost-opt-role" {
  name = "OptimizationDataRoleStack"
  template_url = "https://aws-well-architected-labs.s3-us-west-2.amazonaws.com/Cost/Labs/300_Optimization_Data_Collection/optimisation_read_only_role.yaml"
  capabilities = ["CAPABILITY_NAMED_IAM"]
  parameters = {
    CostAccountID = var.CostAccountID
    MultiAccountRoleName = var.MultiAccountRoleName
    IncludeTAModule = var.IncludeTAModule
    IncludeRightsizingModule = var.IncludeRightsizingModule
    IncludeInventoryCollectorModule = var.IncludeInventoryCollectorModule
    IncludeECSChargebackModule = var.IncludeECSChargebackModule
    IncludeRDSUtilizationModule = var.IncludeRDSUtilizationModule
    IncludeBudgetsModule = var.IncludeBudgetsModule
    IncludeTransitGatewayModule = var.IncludeTransitGatewayModule
  }
}