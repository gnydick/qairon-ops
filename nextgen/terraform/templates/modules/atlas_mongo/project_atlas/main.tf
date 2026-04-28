provider "mongodbatlas" {
  public_key  = var.public_key_atlas
  private_key = var.private_key_atlas
}

data "mongodbatlas_teams" "admin_team_atlas" {
  org_id     = var.org_id_atlas
  name       = var.admin_team_name_atlas
}

data "mongodbatlas_teams" "rw_team_atlas" {
  org_id     = var.org_id_atlas
  name       = var.rw_team_name_atlas
}

resource "mongodbatlas_project" "atlas_project" {
  name   = var.atlas_project_name
  org_id = var.org_id_atlas

  teams {
    team_id    = data.mongodbatlas_teams.admin_team_atlas.team_id
    role_names = ["GROUP_OWNER"]
  }
  teams {
    team_id    = data.mongodbatlas_teams.rw_team_atlas.team_id
    role_names = ["GROUP_READ_ONLY", "GROUP_DATA_ACCESS_READ_WRITE"]
  }
}