#output "dedicated_hosts_ids" {
#  value = {
#    for host in aws_ec2_host.macos_dedicated_host : host.id => host.tags.Name
#  }
#}
#
#output "instance_id" {
#  value = {
#    for instance in aws_instance.macos_instance : instance.host_id => instance.id
#  }
#}
#
#output "secrets" {
#  value = module.secrets.secrets
#}
