## What and why

<!-- One or two sentences. The PR title follows Conventional Commits: feat(scope): …, fix(scope): … -->

## How it was tested

<!-- For a feature: what the reviewer should click through (black-box test). -->

## Checklist

- [ ] Small and single-purpose (one task per branch)
- [ ] Up to date with the base branch, conflicts resolved locally
- [ ] Targets the right branch: `dev` (feature), the release in UAT (`bugfix/*`), the living release (`hotfix/*`)
- [ ] Hotfix only: PATCH bumped in `VERSION`
- [ ] Automated review comments fixed, or answered with a reason and resolved
