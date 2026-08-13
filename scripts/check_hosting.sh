#!/usr/bin/env bash
# refuses to deploy the invite page while android could not verify its links
set -euo pipefail
cd "$(dirname "$0")/.."

links=hosting/public/.well-known/assetlinks.json
if ! grep -Eq '"([0-9A-F]{2}:){31}[0-9A-F]{2}"' "$links"; then
  echo "put the SHA-256 of the Play app signing key in $links" >&2
  exit 1
fi
