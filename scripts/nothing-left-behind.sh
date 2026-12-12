#!/usr/bin/env bash
# "Nothing left behind": a release may merge into the stable branch (main before launch, production after)
# only if it already contains every non-merge commit on that branch. Any commit listed is missing from the
# release: usually a hotfix or QA fix that was never synced.
#
# Usage: scripts/nothing-left-behind.sh <release-commit> [stable-ref]
#   release-commit  the release branch itself (a branch, tag or SHA), NOT a pull request merge preview
#   stable-ref      default: origin/production if it exists, else origin/main
set -euo pipefail

release="${1:?usage: nothing-left-behind.sh <release-commit> [stable-ref]}"
stable="${2:-}"

if [ -z "$stable" ]; then
  if git rev-parse --verify --quiet origin/production >/dev/null; then
    stable=origin/production
  elif git rev-parse --verify --quiet origin/main >/dev/null; then
    stable=origin/main
  else
    echo "No origin/production or origin/main: nothing to compare with."
    exit 0
  fi
fi

missing="$(git rev-list --no-merges --oneline "$release..$stable")"
if [ -n "$missing" ]; then
  echo "::error::$release is missing commits that are already on $stable. Sync them in first (scripts/sync-release.sh)."
  echo "$missing"
  exit 1
fi
echo "Nothing left behind: $release contains every commit on $stable."
