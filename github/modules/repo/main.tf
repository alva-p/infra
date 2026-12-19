# One public repo with the standard every repo follows: PRs merge themselves when CI passes,
# merged branches go away, secrets are blocked at push, and the default branch cannot be
# force-pushed or deleted (admins can bypass).

resource "github_repository" "this" {
  # checkov:skip=CKV_GIT_1: these repos are public on purpose (portfolio and open source)
  name       = var.name
  visibility = "public"

  has_issues      = var.has_issues
  has_wiki        = var.has_wiki
  has_projects    = true
  has_discussions = false

  allow_merge_commit     = true
  allow_squash_merge     = true
  allow_rebase_merge     = true
  allow_auto_merge       = true
  delete_branch_on_merge = true

  security_and_analysis {
    secret_scanning {
      status = "enabled"
    }
    secret_scanning_push_protection {
      status = "enabled"
    }
  }

  # Removing a repo from the list must never delete it: archive instead, and refuse by default.
  archive_on_destroy = true
  lifecycle {
    prevent_destroy = true
    # Written by hand on github.com, per repo: not part of the standard.
    ignore_changes = [description, homepage_url, topics, has_downloads, pages, template]
  }
}

# Dependabot alerts for known-vulnerable dependencies.
resource "github_repository_vulnerability_alerts" "this" {
  repository = github_repository.this.name
  enabled    = true
}

resource "github_repository_ruleset" "default_branch" {
  name        = "default branch"
  repository  = github_repository.this.name
  target      = "branch"
  enforcement = "active"

  conditions {
    ref_name {
      include = ["~DEFAULT_BRANCH"]
      exclude = []
    }
  }

  bypass_actors {
    actor_id    = 5 # repository admin role
    actor_type  = "RepositoryRole"
    bypass_mode = "always"
  }

  rules {
    deletion         = true
    non_fast_forward = true

    dynamic "required_status_checks" {
      for_each = length(var.required_checks) > 0 ? [1] : []
      content {
        strict_required_status_checks_policy = false
        dynamic "required_check" {
          for_each = var.required_checks
          content {
            context        = required_check.value
            integration_id = 15368 # GitHub Actions
          }
        }
      }
    }
  }
}
