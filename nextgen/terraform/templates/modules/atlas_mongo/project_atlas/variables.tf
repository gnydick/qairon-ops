variable "public_key_atlas" {
  description = "The public API key for MongoDB Atlas"
}
variable "private_key_atlas" {
  description = "The private API key for MongoDB Atlas"
}

variable "org_id_atlas" {
  description = "Atlas Organization id"
}

variable "atlas_project_name" {
  description = "Name for new Atlas Project"
}

variable "admin_team_name_atlas" {
  description = "Name used for Atlas admin team"
}

variable "rw_team_name_atlas" {
  description = "Name used for Atlas r/w team"
}