variable "name_prefix" {
  type    = string
  default = "role-flip-repro"
}

data "env0_team" "platform" {
  name = "${var.name_prefix}-team"
}

data "env0_project" "payments" {
  name = "${var.name_prefix}-payments"
}

data "env0_project" "payments_npd" {
  name = "${var.name_prefix}-payments-npd"
}

locals {
  project_ids = {
    payments     = data.env0_project.payments.id
    payments_npd = data.env0_project.payments_npd.id
  }

  excluded_projects = ["payments"]
}

resource "env0_custom_role" "elevated" {
  name        = "${var.name_prefix}-elevated-access"
  permissions = ["EDIT_PROJECT_SETTINGS", "VIEW_PROJECT"]
}

resource "env0_team_project_assignment" "elevated" {
  for_each = {
    for k, v in local.project_ids : k => v
    if !contains(local.excluded_projects, v)
  }

  team_id        = data.env0_team.platform.id
  project_id     = each.value
  custom_role_id = env0_custom_role.elevated.id
}
