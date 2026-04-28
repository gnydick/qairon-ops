resource "random_id" "stream_name" {
  byte_length = 8
}


module "secrets" {
  source = "../../sm_secret"
  role_arn = var.role_arn
  secrets = var.secrets
}


resource "aws_cloudformation_stack" "kinesis-log-streamer" {
//  template_url = file(format("%s/20220216092400_datadog_cf_template_forwarder.yaml", path.module))
  template_url = "https://datadog-cloudformation-template.s3.amazonaws.com/aws/forwarder/latest.yaml"
  # name must satisfy regular expression pattern: [a-zA-Z][-a-zA-Z0-9]*
  name =  format("%s-%s",  var.stream_name, random_id.stream_name.hex )
  capabilities = ["CAPABILITY_IAM", "CAPABILITY_NAMED_IAM", "CAPABILITY_AUTO_EXPAND"]

  parameters   = {
    DdApiKeySecretArn  = module.secrets.secrets["dd_api_key"]
    DdSite             = "datadoghq.com"
    FunctionName       = format("%s-%s","datadog-forwarder",random_id.stream_name.hex)
    DdTags = var.dd_tags
  }
}



resource "aws_s3_bucket_notification" "my_bucket_notification" {
  bucket = var.bucket
  lambda_function {
    lambda_function_arn = aws_cloudformation_stack.kinesis-log-streamer.outputs.DatadogForwarderArn
    events              = ["s3:ObjectCreated:*"]
    filter_prefix       = var.function_filter_prefix
    filter_suffix       = ".log.gz"
  }
}