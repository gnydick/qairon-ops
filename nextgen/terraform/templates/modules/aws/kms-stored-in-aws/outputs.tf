output "kms-alias-name" {
  value = aws_kms_alias.kms-alias.name
}

output "kms-alias-id" {
  value = aws_kms_alias.kms-alias.id
}

output "kms-alias-arn" {
  value = aws_kms_alias.kms-alias.arn
}

output "kms-key-id" {
  value = aws_kms_key.kms-key-at-rest.id
}

output "kms-key-arn" {
  value = aws_kms_key.kms-key-at-rest.arn
}
