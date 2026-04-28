module "data_insight-ou" {
  source = "../../../../../../../templates/modules/aws/ou"
  name = "DataInsight"
  parent = var.parent

}