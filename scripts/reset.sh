#!/usr/bin/env bash
# Resets the demo: destroys the env zero environments of the generated service repos, then
# deletes those repos. Only repos named env0-demo-svc-* are touched; tal-backstage never is.
#
# Usage: scripts/reset.sh [--dry-run] [--keep <service>]...
#   --dry-run          list what would be destroyed and deleted, change nothing
#   --keep <service>   leave this service (repo and environments) alone, e.g. --keep demo1
#
# Needs .env with GITHUB_TOKEN (delete_repo scope), ENV0_API_KEY_ID, ENV0_API_KEY_SECRET.
set -euo pipefail
cd "$(dirname "$0")/.."

OWNER=talbal24
PROJECT_ID=e24abfb7-8d2c-4da2-974e-65efacb82bb5
ENV0_API=https://api.env0.com
REPO_PREFIX=env0-demo-svc-

DRY_RUN=false
KEEP=()
while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRY_RUN=true ;;
    --keep) KEEP+=("$2"); shift ;;
    *) echo "Unknown argument: $1"; exit 1 ;;
  esac
  shift
done

set -a; source .env; set +a
ENV0_AUTH="Authorization: Basic $(printf '%s:%s' "$ENV0_API_KEY_ID" "$ENV0_API_KEY_SECRET" | base64)"
export GH_TOKEN="$GITHUB_TOKEN"

env0() { curl -sf -H "$ENV0_AUTH" -H 'Content-Type: application/json' "$@"; }

is_kept() {
  local s
  for s in "${KEEP[@]+"${KEEP[@]}"}"; do [ "$s" = "$1" ] && return 0; done
  return 1
}

services=()
for repo in $(gh repo list "$OWNER" --limit 500 --json name -q '.[].name' | grep "^${REPO_PREFIX}" || true); do
  svc="${repo#"$REPO_PREFIX"}"
  is_kept "$svc" || services+=("$svc")
done

if [ ${#services[@]} -eq 0 ]; then
  echo "No ${REPO_PREFIX}* repos to reset."
  exit 0
fi

all_envs=$(env0 "$ENV0_API/environments?projectId=$PROJECT_ID")

# Lines of "<id> <name> <status>" for the service's dev/prod environments that aren't archived.
envs_for() {
  echo "$all_envs" | python3 -c '
import sys, json, re
svc = sys.argv[1]
for e in json.load(sys.stdin):
    if re.fullmatch(re.escape(svc) + r"-(dev|prod)", e["name"]) and not e.get("isArchived"):
        print(e["id"], e["name"], e["status"])
' "$1"
}

echo "Will reset:"
for svc in "${services[@]}"; do
  echo "  repo $OWNER/$REPO_PREFIX$svc"
  envs_for "$svc" | while read -r id name status; do echo "    env zero environment $name ($status)"; done
done
[ ${#KEEP[@]} -gt 0 ] && echo "Keeping: ${KEEP[*]}"

if $DRY_RUN; then
  echo "Dry run: nothing changed."
  exit 0
fi

read -r -p "Destroy these environments and delete these repos? Type 'yes' to continue: " answer
[ "$answer" = "yes" ] || { echo "Cancelled."; exit 1; }

status_of() {
  env0 "$ENV0_API/environments/$1" | python3 -c 'import sys,json; print(json.load(sys.stdin)["status"])'
}

for svc in "${services[@]}"; do
  ok=true
  while read -r id name status; do
    [ -z "$id" ] && continue
    if [ "$status" != "INACTIVE" ]; then
      echo "Destroying $name..."
      env0 -X POST "$ENV0_API/environments/$id/destroy" -d '{}' >/dev/null
      told=false
      for _ in $(seq 1 120); do
        status=$(status_of "$id")
        case "$status" in
          INACTIVE) break ;;
          WAITING_FOR_USER)
            if ! $told; then
              echo "  $name is waiting for destroy approval (the approval policy asks for one):"
              echo "  https://app.env0.com/p/$PROJECT_ID/environments/$id"
              told=true
            fi
            ;;
          FAILED|*FAIL*|CANCELLED|ABORTED) break ;;
        esac
        sleep 10
      done
      echo "  $name: $status"
    fi
    [ "$status" = "INACTIVE" ] || ok=false
  done <<< "$(envs_for "$svc")"

  if $ok; then
    gh repo delete "$OWNER/$REPO_PREFIX$svc" --yes
  else
    echo "Kept repo $OWNER/$REPO_PREFIX$svc because an environment didn't finish destroying."
  fi
done

echo "Done. Backstage drops deleted services on its next GitHub scan (about a minute)."
