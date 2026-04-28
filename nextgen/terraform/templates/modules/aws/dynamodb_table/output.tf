output "dynamodb_table_arn" {
  value = aws_dynamodb_table.dynamodb_table.arn
}

output "dynamodb_table_name" {
  value = aws_dynamodb_table.dynamodb_table.name
}

output "dynamodb_table_range_key" {
  value = aws_dynamodb_table.dynamodb_table.range_key
}

output "dynamodb_table_hash_key" {
  value = aws_dynamodb_table.dynamodb_table.hash_key
}

output "dynamodb_table_point_in_time_recovery" {
  value = aws_dynamodb_table.dynamodb_table.point_in_time_recovery
}

output "dynamodb_table_stream_enabled" {
  value = aws_dynamodb_table.dynamodb_table.stream_enabled
}

output "dynamodb_table_stream_arn" {
  value = aws_dynamodb_table.dynamodb_table.stream_arn
}

