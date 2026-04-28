output "helix-bash" {
  value = data.template_file.helix_user_data.rendered
}

output "swarm-bash" {
  value = data.template_file.swarm_user_data.rendered
}

output "helix_sg_id" {
  value = aws_security_group.helix-sg.id
}

output "swarm_sg_id" {
  value = aws_security_group.swarm-sg.id
}

output "helix_eip_private" {
  value = aws_eip.helix_eip.private_ip
}

output "helix_eip_public" {
  value = aws_eip.helix_eip.public_ip
}

output "swarm_eip_private" {
  value = aws_eip.swarm_eip.private_ip
}
output "swarm_eip_public" {
  value = aws_eip.swarm_eip.public_ip
}
output "master-password" {
  value = random_password.p4-master-password.result
}