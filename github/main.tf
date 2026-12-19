# Every public repo of alva-p that is not a fork or archived. Adding one here applies the standard
# (modules/repo); removing one is refused (prevent_destroy): to stop managing a repo, use a
# `removed` block, which leaves the repo as it is on GitHub.

locals {
  repos = {
    # repos whose CI comes from alva-p/pipelines: those checks must pass before main moves
    homelab   = { required_checks = ["lint / lint", "tests"] }
    pipelines = { required_checks = ["actionlint", "bash / lint", "python / lint-test", "node / build-test", "terraform / check"] }
    yt-jam    = { required_checks = ["test / build-test", "image / build"] }
    infra     = { required_checks = ["github / check"] } # this repo

    defi = { has_wiki = false }

    "mazo-de-nix"                     = {}
    ECOToken                          = {}
    "ecobici-pipeline"                = {}
    unffold                           = {}
    audits                            = {}
    "ethereum-infra-lab-"             = {}
    Argus4626                         = {}
    "coldcard-weak-rng-research"      = {}
    "chainlink-integration-audit-kit" = {}
    "ERC-4626-Vault-Security-Lab"     = {}
    "LEMON-UNO"                       = {}
    "minecraft-web3"                  = {}
    Lottery                           = {}
    "foundry-fund-me"                 = {}
  }
}

module "repo" {
  source   = "./modules/repo"
  for_each = local.repos

  name            = each.key
  required_checks = try(each.value.required_checks, [])
  has_wiki        = try(each.value.has_wiki, true)
}
