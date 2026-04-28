module "qairon_dmz-ou" {
  source = "../../../../../../../templates/modules/aws/ou"
  name = "qairon DMZ"
  parent = var.parent

}