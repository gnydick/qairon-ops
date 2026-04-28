module "inactive-ou" {
  source = "../../../../../../../templates/modules/aws/ou"
  name = "Inactive"
  parent = var.parent

}