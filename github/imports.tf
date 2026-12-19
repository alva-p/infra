# The repos already exist: the first apply adopts them instead of creating them.
import {
  for_each = local.repos
  to       = module.repo[each.key].github_repository.this
  id       = each.key
}

# homelab's ruleset was created by hand before this repo existed.
import {
  to = module.repo["homelab"].github_repository_ruleset.default_branch
  id = "homelab:29700603"
}
