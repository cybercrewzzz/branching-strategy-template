# Cheat sheet

Every change to `dev`, `release/*`, `main` and `production` is a pull request. The jobs do the tagging and syncing.

## Feature (both stages)

```sh
git fetch origin && git checkout -b feature/auth origin/dev
git pull --rebase origin dev                      # before the PR
gh pr create --base dev --title "feat(auth): add login"
gh pr merge --squash --delete-branch              # after review and green checks
```

## Cut a release (release managers, in the release window)

```sh
# the last PR into dev sets VERSION, e.g. "chore(release): v0.2.0"
git fetch origin && git checkout -b release/v0.2.0 origin/dev
git push -u origin release/v0.2.0                 # deploys to UAT
```

After the cut, only `bugfix/*` pull requests go in. A feature that missed the cut goes in the next release.

## Bug found in UAT

```sh
git fetch origin && git checkout -b bugfix/login-crash origin/release/v0.2.0
gh pr create --base release/v0.2.0 --title "fix(auth): login crash"
gh pr merge --merge --delete-branch
```

The version doesn't change. The release is only released once it reaches `main` / `production`.

## Go live

```sh
gh pr create --base main --head release/v0.2.0 --title "release: v0.2.0"   # production after launch
gh pr merge release/v0.2.0 --merge                                          # after approval and green checks
```

`release.yml` then tags `v0.2.0`, publishes the release notes and opens the sync PR into `dev`. Merge that with a
merge commit. Then:

- Before launch: delete the release with `git push origin --delete release/v0.2.0`.
- After launch: keep it (it is the living release) and delete the previous one.

## Hotfix (after launch)

```sh
git fetch origin && git checkout -b hotfix/mem-crash origin/release/v1.2.0   # the living release
# fix, and bump PATCH in VERSION: 1.2.0 -> 1.2.1
gh pr create --base release/v1.2.0 --title "fix(pay): prevent memory leak"
gh pr merge --merge --delete-branch
gh pr create --base production --head release/v1.2.0 --title "release: v1.2.1"
```

`hotfix-sync.yml` opens sync PRs into `dev` and the waiting release. If one conflicts, resolve it on its
`sync/...` branch.

## Remove a feature that failed UAT

```sh
git fetch origin && git checkout -b bugfix/revert-login-redesign origin/release/v1.3.0
git revert <squash-commit-sha>                    # a plain revert: features are single squash commits
gh pr create --base release/v1.3.0 --title "revert: login redesign"
```

To bring it back later, revert the revert on a new `feature/*` branch and add the fix.
