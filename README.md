# env0 team role flip reproduction

Two env0 environments give the same team a role on the same project. env0 keeps one role per team per project, so each deployment overwrites the role the other environment set. The team's role on the project changes on every deployment.

## Recording

A run of this repository in env0: two environments, the role flipping on every deployment, the bug, and the fix. Full video: [docs/env0-role-flip-repro.mp4](docs/env0-role-flip-repro.mp4).

![env0 team role flip reproduction](docs/env0-role-flip-repro.gif)

## What is in this repository

| Directory | What it does |
| --- | --- |
| `env0-projects/` | Creates a team and two projects (`payments`, `payments-npd`). Gives the team the `Deployer` role on `payments`. |
| `env0-variable-sets/` | Creates a custom role. Gives the team the custom role on every project except the ones in `excluded_projects`. |

The exclusion filter in `env0-variable-sets/main.tf` has a bug:

```hcl
for k, v in local.project_ids : k => v
if !contains(local.excluded_projects, v)
```

`local.project_ids` maps project names to project IDs. `k` is the name and `v` is the ID. The filter compares the ID with a list of names, so it never excludes a project. The team gets the custom role on `payments` too, and the two environments fight over the role.

The fix is to compare the name: `contains(local.excluded_projects, k)`.

## Before you start

You need an env0 organization API key with the Admin role. The code creates a team, projects and a custom role, so a project-level key is not sufficient.

Set these environment variables for each environment (in env0) or in your shell (local run):

| Variable | Value |
| --- | --- |
| `ENV0_API_KEY` | API key ID |
| `ENV0_API_SECRET` | API key secret (sensitive) |
| `ENV0_API_ENDPOINT` | Optional. Only when you use an env0 API endpoint other than the default |

Set `TF_VAR_name_prefix` to a different value if more than one person runs the reproduction in the same organization.

## Run it in env0

1. Create a template for `env0-projects` and one for `env0-variable-sets` from this repository. Use OpenTofu or Terraform 1.5 or later.
2. Add the variables above to the project, or to each template.
3. Deploy `env0-projects`.
4. Deploy `env0-variable-sets`. The plan creates `env0_team_project_assignment.elevated["payments"]`, although `payments` is excluded.
5. Redeploy `env0-projects`. The plan wants to set `role = "Deployer"` again.
6. Redeploy `env0-variable-sets`. The plan wants to set `custom_role_id` again.
7. Do steps 5 and 6 again. The role changes on every deployment. In the env0 UI, the team's role on `payments` is the role of the last environment that deployed.

## Run it locally

```bash
cd env0-projects && tofu init && tofu apply
cd ../env0-variable-sets && tofu init && tofu apply
cd ../env0-projects && tofu apply
cd ../env0-variable-sets && tofu apply
```

Each `apply` after the first two shows a change to the team's assignment on `payments`.

## Apply the fix

Use the fix in the pull request that changes `v` to `k`. Then:

1. Deploy `env0-variable-sets`. The plan destroys `env0_team_project_assignment.elevated["payments"]`.
2. Deploy `env0-projects` immediately after. Step 1 deletes the team's assignment on `payments`, because env0 has one assignment per team per project. Step 2 gives the team the `Deployer` role again.
3. Deploy both environments again. Both plans show `No changes`.

To prevent the gap between steps 1 and 2, remove the excluded keys from the `env0-variable-sets` state before you deploy the fix:

```bash
tofu state rm 'env0_team_project_assignment.elevated["payments"]'
```

## Clean up

Destroy `env0-variable-sets` first, then `env0-projects`.
