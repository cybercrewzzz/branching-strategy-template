# Changelog

All notable changes to this template are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow
[Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added

- GitHub rulesets for `dev`, `release/**/*`, `main`, `production` and `v*` tags.
- Checks: `build`, `pr-title` (Conventional Commits) and `nothing-left-behind`.
- Release job: tag from `VERSION`, generated release notes, sync PR into `dev`.
- Hotfix sync job: sync PRs into `dev` and the waiting release, with the `VERSION` conflict resolved for the target.
- Staging gate on pull requests into `production`.
- Setup guide, cheat sheet and "From v0 to v1" guide.
