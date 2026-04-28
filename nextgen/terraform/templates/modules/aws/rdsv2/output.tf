output "db_subnet_group_id" {
  description = "The db subnet group name"
  value       = element(concat(aws_db_subnet_group.subnet_group.*.id, [""]), 0)
}

output "db_subnet_group_arn" {
  description = "The ARN of the db subnet group"
  value       = element(concat(aws_db_subnet_group.subnet_group.*.arn, [""]), 0)
}

output "db_parameter_group_id" {
  description = "The db parameter group id"
  value       = element(concat(aws_db_parameter_group.db_parameter_group.*.id, [""]), 0)
}

output "db_parameter_group_arn" {
  description = "The ARN of the db parameter group"
  value       = element(concat(aws_db_parameter_group.db_parameter_group.*.arn, [""]), 0)
}

output "db_instance_address" {
  description = "The address of the RDS instance"
  value       = aws_db_instance.db_instance.*.address
}

output "db_instance_arn" {
  description = "The ARN of the RDS instance"
  value       = aws_db_instance.db_instance.*.arn
}

output "db_instance_availability_zone" {
  description = "The availability zone of the RDS instance"
  value       = aws_db_instance.db_instance.*.availability_zone
}

output "db_instance_endpoint" {
  description = "The connection endpoint"
  value       = aws_db_instance.db_instance.*.endpoint
}

output "db_instance_id" {
  description = "The RDS instance ID"
  value       = aws_db_instance.db_instance.*.id
}

output "db_instance_resource_id" {
  description = "The RDS Resource ID of this instance"
  value       = aws_db_instance.db_instance.*.resource_id
}

output "db_instance_status" {
  description = "The RDS instance status"
  value       = aws_db_instance.db_instance.status
}

output "db_instance_identifier" {
  description = "The database name"
  value       = aws_db_instance.db_instance.identifier
}

output "master_rds_user" {
  description = "The master username for the database"
  value       = aws_db_instance.db_instance.username
  sensitive   = true
}

output "db_instance_port" {
  description = "The database port"
  value       = aws_db_instance.db_instance.port
}

output "db_instance_ca_cert_identifier" {
  description = "Specifies the identifier of the CA certificate for the DB instance"
  value       = aws_db_instance.db_instance.ca_cert_identifier
}


