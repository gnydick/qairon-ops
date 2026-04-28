module "qairon_sandbox-ou" {
  source = "../../../../../../../templates/modules/aws/ou"
  name = "qairon Sandbox"
  parent = var.parent

}