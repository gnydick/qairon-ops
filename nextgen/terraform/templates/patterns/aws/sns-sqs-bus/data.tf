data "template_file" "service-subscription-policy" {
  template = file(format("%s/%s/service-sub.json", path.root, var.name_prefix))
}


data "template_file" "integration-test-subscription-policy" {
  template = file(format("%s/%s/int-test-sub.json", path.root, var.name_prefix))
}