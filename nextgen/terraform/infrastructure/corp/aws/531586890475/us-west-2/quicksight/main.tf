module "quicksight" {
  source = "../../../../../../templates/modules/aws/quicksight"
  CostAccountID = var.CostAccountID
  IncludeBudgetsModule = var.IncludeBudgetsModule
  IncludeECSChargebackModule = var.IncludeECSChargebackModule
  IncludeInventoryCollectorModule = var.IncludeInventoryCollectorModule
  IncludeRDSUtilizationModule = var.IncludeRDSUtilizationModule
  IncludeRightsizingModule = var.IncludeRightsizingModule
  IncludeTAModule = var.IncludeTAModule
  IncludeTransitGatewayModule = var.IncludeTransitGatewayModule
  MultiAccountRoleName = var.MultiAccountRoleName
}