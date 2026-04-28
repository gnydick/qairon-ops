variable "name" {
  type = string
}

variable "rest_api_resource_policy" {
  type = string
}

variable "rest_api_key_source" {
  type = string
}

variable "rest_api_description" {
  type = string
}
variable "rest_api_source_ip" {
  type = string
}

variable "stage" {
  type = string
}

variable "http_template_path" {
  type = string
}

variable "endpoint_configuration_types" {
  type = list(string)
}

variable "usage_plan_quota_limit" {
  type = number
}

variable "usage_plan_quota_offset" {
  type = number
}

variable "usage_plan_quota_period" {
  type = string
}

variable "usage_plan_throttle_burst_limit" {
  type = number
}
variable "usage_plan_throttle_rate_limit" {
  type = number
}

variable "http_method" {
  type = string
}
variable "http_path" {
  type = string
}

variable "response_models" {
  type = map(string)
}


#API-Gateway Integration
variable "invoke_arn" {
  type = string
}

variable "api_resource_id" {
  type = string
}

#method auth
variable "auth_type" {
  type = string
}

variable "auth_scope" {
  type = set(string)
}