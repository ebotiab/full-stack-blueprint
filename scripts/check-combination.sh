#!/usr/bin/env bash
# Generate a project from this template (working tree, uncommitted changes included) and run its
# own `make setup` and `make check`. Used by the template's CI and by hand:
#
#   scripts/check-combination.sh <output-dir> [copier --data arguments...]
#   scripts/check-combination.sh /tmp/fsb-default
#   scripts/check-combination.sh /tmp/fsb-railway --data api_deploy=railway --data type_checker=ty
#
# The output directory must not exist. The generated project is committed in a fresh git
# repository first, as a person would, so `copier update` can be tried on it afterwards.
#
# CLOUD_SESSION=1 checks the path of a cloud coding session instead: the project's
# scripts/cloud-setup.sh runs as its SessionStart hook would (it starts the machine's own
# PostgreSQL on the project's port, updates npm, points Playwright at the installed Chrome and
# runs `make setup`), then `make check`. Use a disposable Linux environment with PostgreSQL
# server tools, Chrome and no running Docker. No system service needs to be changed.
#
# When the script ends, passed or failed, it removes what `make setup` started in Docker
# (PostgreSQL, Mailpit) together with its data: the project is throwaway, and a container left
# running blocks the next run of a combination with the same project name. The project's files
# stay; `make db-up` in it starts an empty database again (then `make setup` migrates it).
#
# The generated docker-compose.yml names its Compose project after the project (`name:`), and every
# checkout of a real project with that name shares it. This run uses its own, named after the
# output directory, so the `docker compose down --volumes` at the end never removes a real
# project's database: COMPOSE_PROJECT_NAME comes before `name:`, and make's commands inherit it.
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "usage: $0 <output-dir> [--data key=value ...]" >&2
  exit 2
fi
out=$1
shift
template=$(cd "$(dirname "$0")/.." && pwd)

if [ -e "$out" ]; then
  echo "$out already exists: pick a new directory." >&2
  exit 2
fi

echo "==> copier copy --defaults $* → $out"
copier copy --defaults --vcs-ref HEAD "$@" "$template" "$out"

cd "$out"
project=$(pwd)
COMPOSE_PROJECT_NAME="fsb-check-$(basename "$project" | tr '[:upper:]' '[:lower:]' | tr -c 'a-z0-9_\n-' '-')"
export COMPOSE_PROJECT_NAME
stop_docker() {
  if [ -f "$project/docker-compose.yml" ] && docker info >/dev/null 2>&1; then
    echo "==> docker compose down --volumes"
    (cd "$project" && docker compose down --volumes --remove-orphans) || true
  fi
}
trap stop_docker EXIT

git init -q -b main
git add -A
git -c user.name=template-ci -c user.email=template-ci@example.invalid commit -qm "Generate from template"

make context
# Budget the template's default instructions, leaving room for the project's own notes.
# Projects keep their own Codex limit. This guard only applies to the generator.
wc -lc AGENTS.md
if [ "$(wc -l < AGENTS.md)" -gt 180 ] || [ "$(wc -c < AGENTS.md)" -gt 12288 ]; then
  echo "Move task-specific guidance out of the generated AGENTS.md." >&2
  exit 1
fi
bash -n scripts/cloud-setup.sh

if [ "${CLOUD_SESSION:-}" = 1 ]; then
  if docker info >/dev/null 2>&1; then
    echo "CLOUD_SESSION=1 checks the path without Docker: stop Docker first." >&2
    exit 2
  fi
  echo "==> scripts/cloud-setup.sh, as a cloud session's SessionStart hook runs it"
  env_file=$(mktemp)
  result=$(CLAUDE_CODE_REMOTE=true CLAUDE_ENV_FILE="$env_file" bash scripts/cloud-setup.sh 2>&1)
  echo "$result"
  if ! grep -q "ready: " <<<"$result"; then
    exit 1
  fi
  # What the hook keeps for the session's later commands (E2E_CHROME_PATH).
  # shellcheck disable=SC1090
  . "$env_file"
  # A resumed hook must not "repair" stale contracts and make a broken checkout look green.
  cp backend/openapi.json "$env_file.schema"
  echo '{}' > backend/openapi.json
  bash scripts/cloud-setup.sh --force
  grep -qxF '{}' backend/openapi.json
  # The hook reports failures to the session. An explicit setup must also fail the job.
  mv backend/uv.lock "$env_file.lock"
  result=$(CLAUDE_CODE_REMOTE=true bash scripts/cloud-setup.sh)
  grep -q 'missing backend/uv.lock' <<<"$result"
  if bash scripts/cloud-setup.sh --force; then
    echo "Setup accepted a missing lockfile" >&2
    exit 1
  fi
  grep -qxF '{}' backend/openapi.json
  mv "$env_file.lock" backend/uv.lock
  mv "$env_file.schema" backend/openapi.json
else
  echo "==> make setup"
  make setup
fi
# Commit only setup's expected outputs before verification. A check that rewrites one
# of them or changes any other tracked file must fail the clean-worktree check below.
artifacts=(backend/uv.lock backend/openapi.json)
if [ -f frontend/package.json ]; then
  artifacts+=(frontend/package-lock.json frontend/src/api/schema.d.ts)
fi
git add -- "${artifacts[@]}"
git -c user.name=template-ci -c user.email=template-ci@example.invalid commit -qm "Lockfiles and generated API types"

if [ ! -f frontend/package.json ]; then make check-python; fi
echo "==> make check"
make check

# Open the repository root as VS Code does. The server must find backend imports without an
# activated virtual environment, including when Pyright is the required CLI checker.
echo "==> ty check (VS Code workspace root)"
backend/.venv/bin/ty check --error-on-warning

# The Railway matrix row includes TypeScript. Validate IaC against the actual SDK
# without credentials, contacting a Railway project or applying infrastructure changes.
if [ -f .railway/railway.ts ] && [ -x frontend/node_modules/.bin/tsc ]; then
  echo "==> Railway configuration types"
  (
    cd .railway
    npm install --ignore-scripts --package-lock=false
    ../frontend/node_modules/.bin/tsc --noEmit --target esnext --module nodenext --strict --skipLibCheck railway.ts
  )
fi

if [ -n "$(git status --porcelain)" ]; then
  echo "make check left the worktree dirty:" >&2
  git status --short >&2
  exit 1
fi
echo "==> $out passed."
