output "gsg-role-name" {
  value = aws_iam_role.node-instance-role.name
}

output "gsg-role-arn" {
  value = aws_iam_role.node-instance-role.arn
}

output "game-server-group-arn" {
  value = aws_gamelift_game_server_group.gsg.arn
}


output "auto-scaling-group-arn" {
  value = aws_gamelift_game_server_group.gsg.auto_scaling_group_arn
}


output "game-server-group-name" {
  value = aws_gamelift_game_server_group.gsg.game_server_group_name
}


