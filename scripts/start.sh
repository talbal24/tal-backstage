#!/usr/bin/env bash
# Starts Backstage with the variables from .env. Needs Node 24 and Yarn (via corepack).
set -euo pipefail
cd "$(dirname "$0")/.."
[ -f .env ] || { echo "Missing .env - copy .env.example to .env and fill it in."; exit 1; }
set -a; source .env; set +a
for v in GITHUB_TOKEN ENV0_API_KEY_ID ENV0_API_KEY_SECRET; do
  [ -n "${!v:-}" ] || { echo "$v is empty in .env"; exit 1; }
done
# env zero API uses basic auth: base64 of "<key id>:<key secret>".
ENV0_ACCESS_TOKEN=$(printf '%s:%s' "$ENV0_API_KEY_ID" "$ENV0_API_KEY_SECRET" | base64)
export ENV0_ACCESS_TOKEN
exec yarn start
