#!/usr/bin/env bash
# Opens "sync" pull requests from a release branch into dev and into the waiting release, so no fix is
# forgotten (the anti-amnesia sync). Used by .github/workflows/release.yml (after go-live) and
# .github/workflows/hotfix-sync.yml (after a hotfix). Needs git and the GitHub CLI (gh), with GH_TOKEN set.
#
# Usage: scripts/sync-release.sh <release-branch> [target ...]
#   release-branch  for example release/v1.2.0
#   target          default: dev and every other release/* branch on origin (the waiting release)
#
# For each target it creates sync/v<version>-into-<target> from the target and merges the release into it.
# - A conflict only in VERSION is expected after a hotfix (1.2.1 against 1.3.0): the target keeps its version.
# - Any other conflict: the branch is created from the release instead, and the PR says how to resolve it on
#   that branch. The conflict is never resolved on a protected branch.
# Optional env: PR_ASSIGNEE (who resolves conflicts, e.g. the hotfix author).
set -euo pipefail

release="${1:?usage: sync-release.sh <release-branch> [target ...]}"
shift || true
git fetch --quiet origin

if ! git rev-parse --verify --quiet "origin/$release" >/dev/null; then
  echo "::error::origin/$release does not exist"
  exit 1
fi

targets=("$@")
if [ ${#targets[@]} -eq 0 ]; then
  targets=(dev)
  while read -r ref; do
    name="${ref#origin/}"
    [ "$name" != "$release" ] && targets+=("$name")
  done < <(git for-each-ref --format='%(refname:short)' 'refs/remotes/origin/release/')
fi

version="$(git show "origin/$release:VERSION" | tr -d '[:space:]')"

for target in "${targets[@]}"; do
  if ! git rev-parse --verify --quiet "origin/$target" >/dev/null; then
    echo "Skip $target: no such branch on origin."
    continue
  fi
  if git merge-base --is-ancestor "origin/$release" "origin/$target"; then
    echo "Skip $target: it already contains $release."
    continue
  fi

  branch="sync/v${version}-into-${target//\//-}"
  if git rev-parse --verify --quiet "origin/$branch" >/dev/null; then
    echo "Skip $target: $branch already exists (an open sync is waiting for review)."
    continue
  fi

  conflict=false
  git checkout --quiet -B "$branch" "origin/$target"
  if ! git merge --no-ff --no-commit "origin/$release" >/dev/null 2>&1; then
    unmerged="$(git diff --name-only --diff-filter=U)"
    if [ "$unmerged" = "VERSION" ]; then
      git checkout --ours -- VERSION
      git add VERSION
    else
      git merge --abort
      git checkout --quiet -B "$branch" "origin/$release"
      conflict=true
    fi
  fi
  if [ "$conflict" = false ]; then
    git commit --quiet --no-edit -m "chore: sync v${version} into ${target}"
  fi
  git push --quiet -u origin "$branch"

  body="Automatic sync of \`$release\` (v${version}) into \`$target\`, so every fix reaches it.
Merge this pull request with a **merge commit**."
  if [ "$conflict" = true ]; then
    body="$body

**Conflicts.** This branch is the release as it is. Resolve on this branch, never on \`$target\`:

\`\`\`
git fetch origin && git checkout $branch
git merge origin/$target   # resolve; in VERSION keep $target's version
git push
\`\`\`
If \`$target\` is a release waiting in UAT, UAT re-tests the area of this fix."
  fi

  args=(--base "$target" --head "$branch" --title "chore: sync v${version} into ${target}" --body "$body")
  [ -n "${PR_ASSIGNEE:-}" ] && args+=(--assignee "$PR_ASSIGNEE")
  gh pr create "${args[@]}"
done
