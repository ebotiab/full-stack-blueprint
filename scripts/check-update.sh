#!/usr/bin/env bash
# Check that `copier update` applies cleanly: generate a project from the template's current
# commit, add to it what a real project adds (a make target in project.mk, its own text between
# the project markers of AGENTS.md and README.md), change a copy of the template in the lines
# next to those places, update the project and verify that both sides' changes are there with no
# conflicts. Then turn on sign-in (`--data auth=sessions`) and the visor with several screens
# (`--data visor=app`) the same way, as an existing project would. Needs only git, copier and make
# (no make setup).
#
#   scripts/check-update.sh <work-dir>
set -euo pipefail

if [ $# -ne 1 ] || [ -e "$1" ]; then
  echo "usage: $0 <work-dir that does not exist yet>" >&2
  exit 2
fi
work=$1
template=$(cd "$(dirname "$0")/.." && pwd)
git_id=(-c user.name=template-ci -c user.email=template-ci@example.invalid)

# edit <file> <text> <replacement>: replace the one occurrence of <text>; fail if it is not there
# exactly once, so a template change that moves these lines breaks this check loudly.
edit() {
  python3 - "$@" <<'EOF'
import sys
from pathlib import Path

path, old, new = Path(sys.argv[1]), sys.argv[2], sys.argv[3]
text = path.read_text()
if text.count(old) != 1:
    sys.exit(f"{path}: expected exactly one {old!r}, found {text.count(old)}")
path.write_text(text.replace(old, new))
EOF
}

mkdir -p "$work"
# A copy of the template with its current state committed, so the test never touches the real one.
python3 - "$template" "$work/template" <<'PY'
import shutil
import sys

shutil.copytree(
    sys.argv[1],
    sys.argv[2],
    symlinks=True,
    ignore=shutil.ignore_patterns(".git", "node_modules", ".venv", "site", ".cache"),
)
PY
git -C "$work/template" init -q -b main
git -C "$work/template" add -A
git "${git_id[@]}" -C "$work/template" commit -qm "Template under test" --allow-empty

copier copy --defaults --vcs-ref HEAD "$work/template" "$work/project"
git -C "$work/project" init -q -b main
git -C "$work/project" add -A
git "${git_id[@]}" -C "$work/project" commit -qm "Generate from template"

# What a project adds in the places that are its own.
cd "$work/project"
printf '\n.PHONY: demo\ndemo: ## Project target\n\t@echo demo ran\n' >> project.mk
edit AGENTS.md $'<!-- project:start -->\n' $'<!-- project:start -->\nProject instruction line.\n'
edit README.md $'<!-- project:start -->\n' $'<!-- project:start -->\nProject introduction line.\n'
git "${git_id[@]}" commit -qam "Add the project's own target, instructions and introduction"

# The test change: the template's lines right above and below each project place, a new line at
# the end of a file every project has, a new target, and the file a project owns from day one.
marker="Template update test line."
cd "$work/template/template"
printf '\n%s\n' "$marker" >> AGENTS.md.jinja
edit AGENTS.md.jinja $'("Template updates").\n\n<!-- project:start -->' \
  $'("Template updates"). Template text above.\n\n<!-- project:start -->'
edit AGENTS.md.jinja $'<!-- project:end -->\n\n## Where things are' \
  $'<!-- project:end -->\n\n## Where things are (template text below)'
edit README.md.jinja $'("Template updates"). -->\n\n<!-- project:start -->' \
  $'("Template updates"). Template text above. -->\n\n<!-- project:start -->'
edit README.md.jinja $'<!-- project:end -->\n\n- **API**:' \
  $'<!-- project:end -->\n\n- **API** (template text below):'
edit Makefile.jinja $'\n-include project.mk\n' \
  $' Template text above.\n-include project.mk\n\ntemplate-target: ## Template target\n\t@true\n'
printf '# A later version of the starting file.\n' >> project.mk.jinja
git "${git_id[@]}" -C "$work/template" commit -qam "Test change"

cd "$work/project"
copier update --defaults --vcs-ref HEAD --conflict inline

if git grep -nE '^(<<<<<<<|>>>>>>>)' -- . ':!*.lock' || find . -name '*.rej' -not -path './.git/*' | grep -q .; then
  echo "copier update left conflicts." >&2
  exit 1
fi
expect() { # expect <file> <text> <what it shows>
  grep -qF -- "$2" "$1" || { echo "After copier update, $1 lacks \"$2\": $3." >&2; exit 1; }
}
expect AGENTS.md "$marker" "the template's change did not reach the project"
expect AGENTS.md "Template text above." "the template's change above the project section was lost"
expect AGENTS.md "(template text below)" "the template's change below the project section was lost"
expect AGENTS.md "Project instruction line." "the project's own instructions were lost"
expect README.md "Template text above." "the template's change above the project section was lost"
expect README.md "(template text below)" "the template's change below the project section was lost"
expect README.md "Project introduction line." "the project's own introduction was lost"
expect Makefile "template-target:" "the template's new target did not reach the project"
expect project.mk "demo: ## Project target" "the project's own target was lost"
if grep -qF "A later version of the starting file." project.mk; then
  echo "copier update changed project.mk, which belongs to the project." >&2
  exit 1
fi
help=$(make help)
for target in demo template-target; do
  grep -qE "^  make $target " <<<"$help" || { echo "make help does not list '$target'." >&2; exit 1; }
done
[ "$(make demo)" = "demo ran" ] || { echo "make demo, defined in project.mk, did not run." >&2; exit 1; }
echo "==> copier update applied cleanly:"
git status --short

git add -A
git "${git_id[@]}" commit -qm "Update from template"
copier update --defaults --vcs-ref HEAD --data auth=sessions --conflict inline
if [ ! -f backend/src/my_project/auth/deps.py ] || [ ! -f backend/src/my_project/db/migrations/0002_auth.sql ]; then
  echo "copier update --data auth=sessions did not add the auth package and its migration." >&2
  exit 1
fi
if git grep -nE '^(<<<<<<<|>>>>>>>)' -- . ':!*.lock' || find . -name '*.rej' -not -path './.git/*' | grep -q .; then
  echo "copier update --data auth=sessions left conflicts." >&2
  exit 1
fi
echo "==> turning on auth=sessions applied cleanly:"
git status --short

git add -A
git "${git_id[@]}" commit -qm "Turn on sign-in"
copier update --defaults --vcs-ref HEAD --data visor=app --conflict inline
for file in frontend/src/api/queryClient.ts frontend/src/messages/MessageList.tsx frontend/e2e/messages.spec.ts; do
  [ -f "$file" ] || { echo "copier update --data visor=app did not add $file." >&2; exit 1; }
done
grep -qF '<Routes>' frontend/src/App.tsx \
  || { echo "copier update --data visor=app did not turn App.tsx into the table of screens." >&2; exit 1; }
if git grep -nE '^(<<<<<<<|>>>>>>>)' -- . ':!*.lock' || find . -name '*.rej' -not -path './.git/*' | grep -q .; then
  echo "copier update --data visor=app left conflicts." >&2
  exit 1
fi
echo "==> turning on visor=app applied cleanly:"
git status --short
