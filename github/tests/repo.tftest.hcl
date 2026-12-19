# Runs offline: the GitHub provider is mocked, so these check the module's logic, not GitHub.
mock_provider "github" {}

run "checks_become_a_required_rule" {
  command = plan
  module {
    source = "./modules/repo"
  }
  variables {
    name            = "example"
    required_checks = ["lint / lint", "tests"]
  }

  assert {
    condition     = length(github_repository_ruleset.default_branch.rules[0].required_status_checks[0].required_check) == 2
    error_message = "every required check must reach the ruleset"
  }
}

run "no_checks_no_status_rule" {
  command = plan
  module {
    source = "./modules/repo"
  }
  variables {
    name = "example"
  }

  assert {
    condition     = length(github_repository_ruleset.default_branch.rules[0].required_status_checks) == 0
    error_message = "a repo without CI must not require checks that never run (nothing could merge)"
  }
}

run "standard_is_on" {
  command = plan
  module {
    source = "./modules/repo"
  }
  variables {
    name = "example"
  }

  assert {
    condition = alltrue([
      github_repository.this.allow_auto_merge,
      github_repository.this.delete_branch_on_merge,
      github_repository.this.archive_on_destroy,
      github_repository_ruleset.default_branch.rules[0].non_fast_forward,
      github_repository_ruleset.default_branch.rules[0].deletion,
    ])
    error_message = "the standard settings must be on for every repo"
  }
}
