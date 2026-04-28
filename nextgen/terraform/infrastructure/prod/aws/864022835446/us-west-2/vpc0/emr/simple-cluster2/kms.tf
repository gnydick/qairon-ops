resource "aws_kms_key" "emr-kms-key" {
  description = "emr kms key"
}

resource "random_id" "kms_alias_random" {
  byte_length = 0
}

resource "aws_kms_alias" "emr-kms-key-alias" {
  target_key_id = aws_kms_key.emr-kms-key.arn
  name_prefix   = format("alias/%s-%s-%s", local.cur_dir, var.environment, var.dept)
}
