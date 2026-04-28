variable "connection_type" {
  type = string
}

variable "content_handling" {
  type = string
}

variable "http_method" {
  type = string
}

variable "integration_method" {
  type = string
}

variable "passthrough_behavior" {
  type = string
}

variable "request_template" {
  type = string
}

variable "integration_timeout_ms" {
  type = number
}

variable "integration_request_parameters" {
  type = map(string)
}

variable "integration_response_status_code" {
  type = string
}

variable "integration_type" {
  type = string
}

variable "integration_uri" {
  type = string
}

variable "rest_api_resource_id" {
  type = string
}

variable "rest_api_id" {
  type = string
}