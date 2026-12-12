#!/usr/bin/env bash
# Live deploy (live production only): runs when a release PR merges into `production`, after the staging gate
# passed on that PR. Deploy the exact code that passed Staging. Until you configure it, it FAILS on purpose,
# so no version is tagged as live without a deploy.
set -euo pipefail

echo "::error::The live deploy is not configured. Edit scripts/deploy.sh."
exit 1
