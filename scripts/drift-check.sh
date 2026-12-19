#!/usr/bin/env bash
# Weekly: alerts Discord when GitHub no longer matches github/ (a setting changed by hand on github.com).
# Runs on the home server, where the state lives. Exit 1 on a failed plan, so OnFailure alerts too.
#   drift-check    (TOKEN_USER: the account whose `gh` login gives the token)
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")/../github"
GITHUB_TOKEN=$(runuser -u "${TOKEN_USER:?}" -- gh auth token)
export GITHUB_TOKEN
owner=$(stat -c '%u:%g' .)  # files terraform writes keep the repo owner, not root
tf() { docker run --rm --user "$owner" -e HOME=/tmp -e TF_IN_AUTOMATION=1 -e GITHUB_TOKEN -v "$PWD:/w" -w /w hashicorp/terraform:1.17.3 "$@"; }

tf init -input=false -no-color >/dev/null
out=$(mktemp); trap 'rm -f "$out"' EXIT
set +e; tf plan -input=false -no-color -lock=false -detailed-exitcode >"$out" 2>&1; code=$?; set -e
# shellcheck disable=SC2016  # the backticks are Discord formatting, not a command
case $code in
  0) echo "no drift" ;;
  2) { grep -E '^  # .* (will be|must be)' "$out" | sed 's/^  # /- /' | head -20; grep -E '^Plan:' "$out"
       printf '\nPara volver a lo que dice el código: `terraform apply` en `infra/github`.'
     } | PATH=$PATH:/usr/local/sbin discord-notify orange "🧭 GitHub cambió por fuera de Terraform" ;;
  *) cat "$out" >&2; exit 1 ;;
esac
