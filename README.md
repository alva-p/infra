# infra

[![ci](https://github.com/alva-p/infra/actions/workflows/ci.yml/badge.svg)](https://github.com/alva-p/infra/actions/workflows/ci.yml)

The settings of my GitHub repos, as Terraform. Every public repo follows one standard, and a change to it is a reviewed PR instead of a click on github.com.

## The standard ([`modules/repo`](github/modules/repo/main.tf))

- **PRs merge themselves when CI passes** (auto-merge), and merged branches are deleted.
- **The default branch is protected by a ruleset**: no force-push, no deletion, and for repos with CI from [alva-p/pipelines](https://github.com/alva-p/pipelines), the checks must pass before anything lands. Admins can bypass, for emergencies.
- **Secret scanning with push protection and Dependabot alerts** are on everywhere.
- **Nothing here can delete a repo.** `prevent_destroy` refuses it, and `archive_on_destroy` would archive instead. To stop managing a repo, use a [`removed`](https://developer.hashicorp.com/terraform/language/resources/syntax#removing-resources) block: the repo stays as it is.

Description, topics and Pages are left out on purpose: they are written by hand, per repo.

## Pipeline

| Where | When | What |
|---|---|---|
| GitHub Actions, [`terraform.yml`](https://github.com/alva-p/pipelines/blob/main/.github/workflows/terraform.yml) from alva-p/pipelines | every push / PR | `fmt`, `validate`, [`terraform test`](github/tests/repo.tftest.hcl) (mocked provider, runs offline), tflint, Checkov |
| home server, `terraform plan` / `apply` | by hand, after review | changes GitHub |
| home server, [`infra-drift.timer`](systemd/infra-drift.timer) | Mondays 09:10 | [`drift-check`](scripts/drift-check.sh): plans, and alerts Discord if GitHub no longer matches the code |

### Why the plan doesn't run in CI

The state stays on the home server, next to its weekly backup, so nothing about this account lives on a third-party service. The cost is that CI cannot plan: it checks and tests the code, and the plan runs on the server, where the drift check also lives. Moving to a remote backend later is one `terraform init -migrate-state`, and then [`plan: true`](.github/workflows/ci.yml) brings the PR plan comments back.

## Use it

```bash
cd github
export GITHUB_TOKEN=$(gh auth token)
terraform init
terraform plan     # review what would change
terraform apply
```

Adopting a repo that already exists: add it to `local.repos` in [`main.tf`](github/main.tf); the [`import`](github/imports.tf) block takes it over on the next apply, without recreating anything.
