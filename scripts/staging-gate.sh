#!/usr/bin/env bash
# The staging gate (live production only): runs on every pull request into `production`, before it can merge.
# Replace the three steps with your own. Until then it FAILS on purpose: a gate that passes without checking
# anything is worse than no gate.
#
# 1. Copy live data inside the production environment and mask it BEFORE it reaches Staging.
#    Masked data can still be personal data; protect Staging like production unless the copy is anonymous.
#    If the copy or the masking fails, stop here (fail closed). Never fall back to unmasked data.
# 2. Deploy the pull request's code to Staging and run the database migrations.
# 3. Run the data-integrity checks and the smoke tests.
set -euo pipefail

echo "::error::The staging gate is not configured. Edit scripts/staging-gate.sh (see docs/v0-to-v1.md)."
exit 1
