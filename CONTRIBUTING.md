# Contributing

This repository follows its own strategy (the early development stage). In short:

1. Branch `feature/<what>` from `dev`.
2. Open a pull request into `dev` with a Conventional Commits title, such as `feat(sync): skip deleted targets`.
3. It is squash-merged after one review and green checks.
4. Releases are cut from `dev` as `release/vX.Y.Z`, merged into `main` with a merge commit, tagged, and synced back
   into `dev`.

Before you open a pull request, run the scripts you changed against a scratch repository, and say how you tested
them in the PR description.

Changes to the rules themselves (what a branch is for, how versions work) start on the Strategy Hub pages, so the
pages and this template stay the same.
