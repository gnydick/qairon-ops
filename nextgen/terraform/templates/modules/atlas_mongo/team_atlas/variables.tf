variable "atlas_public_key" {
  description = "The public API key for MongoDB Atlas"
}
variable "atlas_private_key" {
  description = "The private API key for MongoDB Atlas"
}

variable "atlas_org_id" {
  description = "Atlas Organization id"
}

variable "team_name_prefix" {}

variable "user_emails" {}

variable "atlas_project_name" {
  description = "Name for new Atlas Project"
}