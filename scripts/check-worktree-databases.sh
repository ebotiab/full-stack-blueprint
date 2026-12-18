#!/usr/bin/env bash
# Exercise the same Git worktree names, Makefile URLs and managed .env files that agents use.
# Runs with only git, Copier and make. The database itself is covered by the combination jobs.
set -euo pipefail
if [ $# -ne 1 ] || [ -e "$1" ]; then
  echo "usage: $0 <new-work-dir>" >&2
  exit 2
fi
mkdir -p "$1"
work=$(cd "$1" && pwd)
template=$(cd "$(dirname "$0")/.." && pwd)
project=$work/main
copier copy --quiet --defaults --vcs-ref HEAD --data project_slug=wt-feature-a-test \
  --data with_frontend=false "$template" "$project"
git -C "$project" init -q -b main
git -C "$project" add -A
git -C "$project" -c user.name=template-ci -c user.email=ci@example.invalid commit -qm generated

long=worktree-name-with-a-common-prefix-longer-than-fifty-five-characters
names=(main feature-a feature_a feature-a-test "${long}-one" "${long}-two")
for name in "${names[@]}"; do
  checkout=$work/$name
  if [ "$name" != main ]; then git -C "$project" worktree add -q --detach "$checkout"; fi
  dev=$(bash "$checkout/scripts/db-name.sh")
  url=$(make -s -C "$checkout" -f Makefile -f - print-test-url <<'MAKE'
print-test-url:
	@printf '%s\n' '$(TEST_DATABASE_URL)'
MAKE
)
  test_db=${url##*/}
  if [ "$name" = main ]; then [ "$dev" = wt_feature_a_test ]; fi
  [ "$test_db" = "$dev-test" ]
  [ "${#test_db}" -le 63 ]
  printf '%s\n' "$dev" "$test_db" >> "$work/names"
done
if [ -n "$(sort "$work/names" | uniq -d)" ]; then
  echo "Two development or test databases have the same name:" >&2
  cat "$work/names" >&2
  exit 1
fi

# Simulate already-provisioned containers to exercise just the .env upgrade path without Docker.
mkdir "$work/bin"
cat > "$work/bin/docker" <<'STUB'
#!/usr/bin/env bash
case "$*" in
  info) exit 0 ;;
  'compose up '*) exit 0 ;;
  'compose exec -T postgres psql '*) cat >/dev/null; echo 1 ;;
  *) exit 1 ;;
esac
STUB
chmod +x "$work/bin/docker"
export PATH="$work/bin:$PATH"
cd "$work/feature-a"
pg=postgresql://wt_feature_a_test:wt_feature_a_test@localhost:5434
key=WT_FEATURE_A_TEST_DATABASE_URL
marker="# This git worktree's own database (make db-up, scripts/db-name.sh)."
printf '%s\n' 'KEEP=value' "$marker" "$key=$pg/wt_feature_a" > backend/.env
make -s db-up
dev=$(bash scripts/db-name.sh)
printf '%s\n' 'KEEP=value' "$marker" "$key=$pg/$dev" > "$work/expected"
cmp "$work/expected" backend/.env
make -s db-up
cmp "$work/expected" backend/.env
printf '%s\n' "$marker" "$key=postgresql://custom/explicit" > backend/.env
cp backend/.env "$work/expected"
make -s db-up
cmp "$work/expected" backend/.env
echo "Worktree database names are disjoint and existing settings are preserved."

# Local make commands must not inherit a remote admin connection. The project-specific key
# also wins over DATABASE_URL and both forms in .env when pydantic-settings loads the CLI.
cat > "$work/bin/uv" <<'STUB'
#!/usr/bin/env bash
printf '%s %s\n' "$*" "$WT_FEATURE_A_TEST_DATABASE_URL"
STUB
chmod +x "$work/bin/uv"
WT_FEATURE_A_TEST_DATABASE_URL=postgresql://remote/example DATABASE_URL=postgresql://other/db \
  make -s dev > "$work/local.log"
grep -qF "migrate $pg/$dev" "$work/local.log"
grep -qF "uvicorn wt_feature_a_test.api.main:app --reload --port 8000 $pg/$dev" "$work/local.log"
cmp "$work/expected" backend/.env
echo "Local migrations and the dev server use this checkout even with a remote URL in the shell."

# In a fresh worktree db-up writes backend/.env. A failed db-up must stop the migration:
# otherwise the CLI uses the main checkout's development database. Skip host tool checks
# here and record uv calls so this failure path runs without Docker or a real database.
# Docker answers but cannot start the containers: without `docker info`, db-up would look
# for a PostgreSQL on the host instead, and the result would depend on the machine.
cd "$work/feature-a-test"
: > scripts/doctor.sh
cat > "$work/bin/docker" <<'STUB'
#!/usr/bin/env bash
case "$*" in
  info) exit 0 ;;
  *) echo 'simulated db-up failure' >&2; exit 1 ;;
esac
STUB
cat > "$work/bin/uv" <<'STUB'
#!/usr/bin/env bash
printf 'uv call: %s\n' "$*"
STUB
chmod +x "$work/bin/uv"
if make -s setup > "$work/setup.log" 2>&1; then
  echo "make setup succeeded after db-up failed" >&2
  exit 1
fi
grep -qx 'simulated db-up failure' "$work/setup.log"
if grep -qE '^uv call: .* migrate( |$)' "$work/setup.log"; then
  echo "make setup called the migrator after db-up failed" >&2
  exit 1
fi
echo "A failed db-up stops the worktree migration."
