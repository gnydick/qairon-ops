output "sg_groups" {
  value = toset([
    for k,v  in aws_security_group.additional_sgs :  v.id
    ])
}
