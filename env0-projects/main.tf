variable "name_prefix" {
  type    = string
  default = "role-flip-repro"
}

resource "env0_team" "platform" {
  name = "${var.name_prefix}-team"
}

resource "env0_project" "payments" {
  name = "${var.name_prefix}-payments"
}

resource "env0_project" "payments_npd" {
  name = "${var.name_prefix}-payments-npd"
}

resource "env0_team_project_assignment" "deployer" {
  team_id    = env0_team.platform.id
  project_id = env0_project.payments.id
  role       = "Deployer"
}

output "team_id" {
  value = env0_team.platform.id
}

output "project_ids" {
  value = {
    payments     = env0_project.payments.id
    payments_npd = env0_project.payments_npd.id
  }
}
