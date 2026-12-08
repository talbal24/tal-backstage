#!/usr/bin/env bash
# Starts Backstage with the variables from .env. Needs Node 24 and Yarn (via corepack).
set -euo pipefail
cd "$(dirname "$0")/.."
[ -f .env ] || { echo "Missing .env - copy .env.example to .env and fill it in."; exit 1; }
set -a; source .env; set +a
for v in GITHUB_TOKEN; do
  [ -n "${!v:-}" ] || { echo "$v is empty in .env"; exit 1; }
done
exec yarn start
