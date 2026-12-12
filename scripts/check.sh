#!/usr/bin/env bash
# Build, test and lint: the "build" required check. Replace the body with your project's commands.
# Until you do, it runs `make check` or `npm run check` if one exists, and otherwise warns.
set -euo pipefail

if [ -f Makefile ] && grep -q '^check:' Makefile; then
  make check
elif [ -f package.json ] && grep -q '"check"' package.json; then
  npm run check
else
  echo "::warning::No checks configured yet. Edit scripts/check.sh to run your build, tests and lint."
fi
