module "s3_warehouse" {
  source            = "../../../../../../../../templates/modules/aws/uber_s3"
  bucket_prefix     = "imvu-datawarehouse"
  sse_algorithm     = "AES256"
  tags              = {}
  bucket_owner_role = ""
  kms_arn           = module.emr-shared-kms.kms-key-arn
  owned             = false
  access_logging    = false
  versioning        = false
}
module "s3_runtime_storage" {
  #  source        = "../../../../../../../../templates/modules/aws/s3_bucket_no_acl_versioned"
  source            = "../../../../../../../../templates/modules/aws/uber_s3"
  bucket_prefix     = format("%s-runtime", var.identifier_prefix)
  bucket_owner_role = element(tolist(data.aws_iam_roles.power-users.arns), 0)
  sse_algorithm     = "AES256"
  tags              = {}
  kms_arn           = module.emr-shared-kms.kms-key-arn
  owned             = false
  access_logging    = true
  versioning        = true

}
module "s3_log_storage" {
  #  source        = "../../../../../../../../templates/modules/aws/s3_bucket_no_acl_no_logging"
  source            = "../../../../../../../../templates/modules/aws/uber_s3"
  bucket_prefix     = format("%s-logs", var.name_db_instance)
  sse_algorithm     = "AES256"
  tags              = {}
  bucket_owner_role = ""
  kms_arn           = module.emr-shared-kms.kms-key-arn
  owned             = false
  access_logging    = false
  versioning        = false
}
