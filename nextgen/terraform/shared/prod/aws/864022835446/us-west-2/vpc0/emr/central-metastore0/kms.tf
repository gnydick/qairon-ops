//TODO: split this module. Mysql provider cannot reach RDS instance before its creation. Creation of user and etc should happen outside.


module "emr-shared-kms" {
  source     = "../../../../../../../../templates/modules/aws/kms-stored-in-aws-atrest-s3-only"
  account_id = data.aws_caller_identity.core-lib.account_id
  key_alias  = format("emr-shared-%s", local.cur_dir)
  region     = var.region
}






