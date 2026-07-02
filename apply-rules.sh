#!/usr/bin/env bash
# Apply the standard branch rules to a repository.
#
#   ./apply-rules.sh <owner>/<repo> [extra-branch ...]
#
# Creates two rulesets (protect-main on the default branch, protect-dev on
# dev + any extra branches given) and enables auto-delete of merged branches.
# Requires: gh (authenticated with repo scope), jq.
set -euo pipefail

repo="${1:?usage: $0 <owner>/<repo> [extra-branch ...]}"
shift
here="$(cd "$(dirname "$0")" && pwd)"

echo "Applying protect-main to $repo"
gh api "repos/$repo/rulesets" -X POST --input "$here/rulesets/protect-main.json" \
  --jq '"  created ruleset \(.name) (#\(.id))"'

branches='"refs/heads/dev"'
for b in "$@"; do branches="$branches,\"refs/heads/$b\""; done

echo "Applying protect-dev to $repo (dev${*:+ $*})"
jq ".conditions.ref_name.include = [$branches]" "$here/rulesets/protect-dev.json" |
  gh api "repos/$repo/rulesets" -X POST --input - \
    --jq '"  created ruleset \(.name) (#\(.id))"'

echo "Enabling auto-delete of merged branches"
gh api "repos/$repo" -X PATCH -f delete_branch_on_merge=true \
  --jq '"  delete_branch_on_merge: \(.delete_branch_on_merge)"'

echo "Done. Verify at https://github.com/$repo/settings/rules"
