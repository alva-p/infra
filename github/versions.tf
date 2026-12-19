terraform {
  required_version = ">= 1.7" # mock providers in tests/

  required_providers {
    github = {
      source  = "integrations/github"
      version = "~> 6.0"
    }
  }

  # shortcut: state stays on the home server (it is in the weekly backup), so CI runs checks and
  # tests but not the plan. Moving to a remote backend is one `terraform init -migrate-state`.
  backend "local" {}
}

# Token from the environment (GITHUB_TOKEN), never from a file in this repo.
provider "github" {
  owner = "alva-p"
}
