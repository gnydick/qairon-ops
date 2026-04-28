data "aws_s3_bucket" "src_warehouse_bucket" {
  bucket = "imvu-data4dev-int"
}

data "aws_s3_bucket" "src_uphold_bucket" {
  bucket = "imvu-uphold-int"
}