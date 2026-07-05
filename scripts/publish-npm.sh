#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
STAGE="$(node "$ROOT/scripts/prepare-npm-package.mjs")"

if [[ ! -f "$ROOT/README.npm.md" ]]; then
  echo "README.npm.md is missing" >&2
  exit 1
fi

npm pack --dry-run --json --ignore-scripts "$STAGE"

cd "$STAGE"
if npm publish --access public --auth-type=web; then
  :
else
  status=$?
  echo "publish remediation blocked: npm publish failed. If npm reports EOTP, owner browser auth or OTP is required before retry." >&2
  exit "$status"
fi
