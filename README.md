# Branching strategy template

A starting point for a repository that follows the Cyber Crewz branching strategies from the
[Strategy Hub](https://learn.cybercrewz.com/branching):

- [Early development (MVP)](https://learn.cybercrewz.com/branching/early-development): `v0.x.x`, before launch.
- [Live production](https://learn.cybercrewz.com/branching/live-production): `v1.0.0` and later, including "From v0 to v1".

It contains the strategy as files: GitHub rulesets, pull request checks, the release job, and the sync job that
keeps fixes from getting lost. Add your own code and build commands. The branch rules are already in place.

Built and maintained by the Cyber Crewz team. Last checked against the strategies: 13 December 2026.

## What's inside

| Path | What it does |
| --- | --- |
| `.github/rulesets/*.json` | Branch and tag protection for `dev`, `release/**/*`, `main`, `production` and `v*` tags, to import in GitHub |
| `.github/workflows/checks.yml` | The `build` check: runs `scripts/check.sh` (your build, tests and lint) |
| `.github/workflows/pr-title.yml` | The `pr-title` check: PR titles follow Conventional Commits |
| `.github/workflows/nothing-left-behind.yml` | The `nothing-left-behind` check: a release can't merge while it is missing a commit already on `main` / `production` |
| `.github/workflows/release.yml` | After a release PR merges: deploy (live only), tag `vX.Y.Z` from `VERSION`, publish release notes, open the sync PR into `dev` |
| `.github/workflows/hotfix-sync.yml` | After a `hotfix/*` PR merges into the living release: sync PRs into `dev` and the waiting release |
| `.github/workflows/staging-gate.yml` | Live only: every PR into `production` deploys to Staging before it can merge |
| `.github/release.yml` | Release-note categories by label |
| `.github/CODEOWNERS`, `pull_request_template.md`, `dependabot.yml` | Code owners, the PR checklist, updates for the Actions |
| `scripts/` | The scripts the workflows run. `check.sh`, `staging-gate.sh` and `deploy.sh` are yours to fill in |
| `VERSION` | The version in the code. The tag is always `v` + this file |
| `docs/` | Setup, day-to-day commands, and the switch from v0 to v1 |

## Quick start

1. Create a repository from this template. Set `VERSION` to `0.0.0` and clear `CHANGELOG.md`.
2. Create `dev` from `main` and make `dev` the default branch.
3. Follow [docs/setup.md](docs/setup.md): repository settings, rulesets, the bot token, environments.
4. Put your build, tests and lint in `scripts/check.sh`.
5. Work as in [docs/cheat-sheet.md](docs/cheat-sheet.md). At launch, follow [docs/v0-to-v1.md](docs/v0-to-v1.md).

## The branches

| Branch | Stage | From | Merges into | Method |
| --- | --- | --- | --- | --- |
| `feature/*` | both | `dev` | `dev` | Squash and Merge |
| `dev` | both | — | (releases are cut from it) | — |
| `release/vX.Y.Z` | both | `dev` | `main` / `production`, then `dev` | Merge commit |
| `bugfix/*` | both | the release in UAT | that release | Merge commit |
| `main` | before launch | — | — | — |
| `production` | after launch (renamed from `main`) | — | — | — |
| `hotfix/*` | after launch | the living release | that release | Merge commit |

Never switch on GitHub's "Require linear history" on these branches: it blocks the merge commits that releases
and syncs depend on.

## License

[MIT](LICENSE)
