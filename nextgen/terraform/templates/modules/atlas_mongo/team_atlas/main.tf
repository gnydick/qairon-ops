provider "mongodbatlas" {
  public_key  = var.atlas_public_key
  private_key = var.atlas_private_key
}

resource "mongodbatlas_teams" "atlas_team" {
  org_id     = var.atlas_org_id
  name       =  format("%s-team", var.team_name_prefix)
  usernames  = var.user_emails
}

