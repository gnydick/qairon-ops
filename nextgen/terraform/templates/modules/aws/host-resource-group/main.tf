data "template_file" "host_resource_group_yaml" {
  template = file("${path.module}/host-resource-group.yaml")
}

resource "aws_cloudformation_stack" "stack" {
  name = var.host_resource_stack_name
  template_body = data.template_file.host_resource_group_yaml.rendered

  parameters = {
    LicenseConfigurationsArns = join(",", var.license_configurations_arns)
    HostResourceGroupName     = var.host_resource_group_name
    HostFamilies              = join(",", var.host_families)
    AutoAllocateHost          = var.auto_allocate_host
    AutoReleaseHost           = var.auto_release_host
  }
}
