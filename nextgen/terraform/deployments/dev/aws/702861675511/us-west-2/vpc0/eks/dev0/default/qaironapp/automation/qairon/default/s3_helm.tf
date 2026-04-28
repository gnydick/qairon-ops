module "helm-bucket" {
  source = "../../../../../../../../../../../../../templates/modules/aws/s3_bucket"
  s3_acl = "private"
  bucket_prefix = "helm-repo-702861675511"
  tags = merge(local.global_tags, local.q_tags)
}


resource "aws_s3_bucket_object" "helm-stable" {
  bucket = module.helm-bucket.bucket_name
  key = "stable/"
  source = "/dev/null"
  acl = "private"
}
