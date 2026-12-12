# Setup

Do this once, right after you create the repository. Names in `code` are GitHub's own settings.

## 1. Branches

```sh
git checkout -b dev main
git push -u origin dev
```

Settings → General → Default branch: **`dev`**. Almost every pull request targets it, and issue keywords such as
`Fixes #12` only close the issue when the pull request merges into the default branch.

## 2. Pull requests (Settings → General → Pull Requests)

- `Allow merge commits`: on (releases, bug fixes, hotfixes, syncs).
- `Allow squash merging`: on, with the default message **Pull request title** (features into `dev`).
- `Allow rebase merging`: off.
- `Automatically delete head branches`: your choice. The release ruleset stops it from deleting release branches.

## 3. Rulesets (Settings → Rules → Rulesets → New ruleset → Import a ruleset)

Import each file in `.github/rulesets/`. GitHub shows the ruleset before you click Create: add the bypass list
there (the files leave it empty on purpose, because the IDs differ per repository).

| File | Import | Bypass list to add |
| --- | --- | --- |
| `dev.json` | now | none |
| `release.json` | now | your release managers (team or role), so they can cut and delete release branches |
| `main.json` | now | none (optional: break-glass, mode **For pull requests only**) |
| `tags.json` | now | your release managers, and the account or app behind `BOT_TOKEN` (the release job creates the tags) |
| `production.json` | at launch (docs/v0-to-v1.md) | break-glass only: at most two named people, mode **For pull requests only** |

Before importing, replace the placeholder in `.github/CODEOWNERS`: `main` and `production` require a code-owner
approval.

**Strict mode** (optional): in `dev`, switch on "Require branches to be up to date before merging",
"Require review from Code Owners" and "Require conversation resolution before merging".

## 4. Bot token (Settings → Secrets and variables → Actions → `BOT_TOKEN`)

The release and sync jobs create tags and open pull requests. With the built-in `GITHUB_TOKEN`, GitHub doesn't
start workflows for those pull requests, so their required checks would never run. Use a GitHub App installation
token or a fine-grained personal access token with **Contents: read and write** and **Pull requests: read and
write** on this repository. Without `BOT_TOKEN`, the jobs fall back to `GITHUB_TOKEN`. That also needs Settings →
Actions → General → "Allow GitHub Actions to create and approve pull requests", and the sync PRs then need a
manual re-run of their checks.

## 5. Environments (Settings → Environments), at launch

- `staging`: used by `staging-gate.yml` on pull requests into `production`. Required by the `production` ruleset.
- `production`: used by `release.yml` to deploy. Deployment branches: **`production` only**. Switch off
  "Allow administrators to bypass configured protection rules".

## 6. Your scripts

- `scripts/check.sh`: your build, tests and lint (the `build` check).
- `scripts/staging-gate.sh` and `scripts/deploy.sh`: at launch. They fail until you fill them in, on purpose.

## 7. Labels (optional)

Create `feature`, `fix`, `hotfix`, `breaking` and `skip-notes` for the release-note categories in
`.github/release.yml`.
