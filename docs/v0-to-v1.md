# From v0 to v1

Launch is a normal release with three extra steps: rename `main`, add the staging gate, keep the release.
Strategy: [Live production, "From v0 to v1"](https://learn.cybercrewz.com/branching/live-production#v0-to-v1).

## 1. Prepare, before the cut

- Fill in `scripts/staging-gate.sh`: copy and mask live data **inside** production, deploy the PR to Staging,
  run migrations and data-integrity checks. If the copy or masking fails, fail the gate.
- Fill in `scripts/deploy.sh` (the live deploy).
- Create the `staging` and `production` environments (docs/setup.md step 5).
- Check workflow files and scripts that name `main`. This template's workflows already list both `main` and
  `production`.

## 2. Cut `release/v1.0.0` from `dev` and run UAT as usual

The last PR into `dev` before the cut sets `VERSION` to `1.0.0`.

## 3. Rename `main` to `production`

Settings → Branches → rename `main` to `production`. GitHub moves the branch protection, open pull requests and
draft releases, and redirects web URLs. It does **not** change `git pull`, raw file URLs, workflow files or ruleset
target patterns. Then:

- Disable or delete the `main (before launch)` ruleset, and import `.github/rulesets/production.json`
  (docs/setup.md step 3).
- Everyone updates their clone:

```sh
git branch -m main production
git fetch origin
git branch -u origin/production production
git remote set-head origin -a
```

## 4. Release v1.0.0

```sh
gh pr create --base production --head release/v1.0.0 --title "release: v1.0.0"
```

The PR deploys to Staging. Once the gate and the checks pass, someone other than the author approves and merges
it: that is the promotion to live. `release.yml` deploys, tags `v1.0.0` and opens the sync PR into `dev`.

## 5. Keep `release/v1.0.0`

It is the first living release: the only place a `hotfix/*` may start from. Delete it only when `v1.1.0` is live.

`dev` stays the default branch. The `v0.x` tags stay: tags don't belong to a branch.
