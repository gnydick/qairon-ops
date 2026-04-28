module "sandbox-ou" {
  source = "../../../../../../../templates/modules/aws/ou"
  name = "Sandbox"
  parent = var.parent
}
