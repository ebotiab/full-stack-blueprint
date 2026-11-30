#!/usr/bin/env bash
# Check the GitHub side of a generated project's agent workflow without touching GitHub:
#
# - `make github-setup` against a fake `gh`: on an empty repository it creates the six labels and
#   the pinned queue issue; a second run writes nothing; labels and a queue issue that already
#   exist are left as they are; a failure to pin ends with a message and a non-zero exit.
# - The issue form and the `write-an-issue` skill name the same sections in the same order.
#
# Needs git, copier, make and jq (no make setup).
#
#   scripts/check-github-setup.sh <work-dir>
set -euo pipefail

if [ $# -ne 1 ] || [ -e "$1" ]; then
  echo "usage: $0 <work-dir that does not exist yet>" >&2
  exit 2
fi
mkdir -p "$1"
work=$(cd "$1" && pwd)
template=$(cd "$(dirname "$0")/.." && pwd)

copier copy --defaults --vcs-ref HEAD "$template" "$work/project" >/dev/null
git -C "$work/project" init -q -b main

# The fake `gh`: labels and issues live in $FAKE_GH/state.json, and every call that would write to
# GitHub is appended to $FAKE_GH/writes. It answers --json/--jq through jq, as gh does, and fails
# on any call the set-up script is not expected to make.
mkdir -p "$work/bin"
cat > "$work/bin/gh" <<'FAKE'
#!/usr/bin/env bash
set -euo pipefail
state=$FAKE_GH/state.json
group=${1:-}
action=${2:-}
shift 2 || true
positional=""
label=""
title=""
jq_expr="."
while [ $# -gt 0 ]; do
  case "$1" in
    --jq) jq_expr=$2; shift 2 ;;
    --label) label=$2; shift 2 ;;
    --title) title=$2; shift 2 ;;
    --json | --limit | --state | --color | --description | --body) shift 2 ;;
    -*) echo "fake gh: unexpected option $1" >&2; exit 97 ;;
    *) positional=$1; shift ;;
  esac
done
save() { jq "$@" "$state" > "$state.new" && mv "$state.new" "$state"; }

case "$group $action" in
  "repo view")
    jq -n -r '{nameWithOwner: "owner/project"}'" | $jq_expr"
    ;;
  "label list")
    jq -r "[.labels[] | {name: .}] | $jq_expr" "$state"
    ;;
  "label create")
    if jq -e --arg name "$positional" '.labels | index($name)' "$state" >/dev/null; then
      echo "label with name \"$positional\" already exists" >&2
      exit 1
    fi
    save --arg name "$positional" '.labels += [$name]'
    echo "label create $positional" >> "$FAKE_GH/writes"
    ;;
  "issue list")
    jq -r --arg label "$label" \
      "[.issues[] | select(.state == \"open\" and (.labels | index(\$label)))] | $jq_expr" "$state"
    ;;
  "issue create")
    number=$(jq '[.issues[].number] | (max // 0) + 1' "$state")
    save --argjson number "$number" --arg title "$title" --arg label "$label" \
      '.issues += [{number: $number, title: $title, labels: [$label], state: "open", isPinned: false}]'
    echo "issue create $number $title" >> "$FAKE_GH/writes"
    echo "https://github.com/owner/project/issues/$number"
    ;;
  "issue pin")
    if [ "$(jq '[.issues[] | select(.isPinned)] | length' "$state")" -ge 3 ]; then
      echo "GraphQL: Maximum 3 pinned issues per repository" >&2
      exit 1
    fi
    save --argjson number "$positional" '(.issues[] | select(.number == $number)).isPinned = true'
    echo "issue pin $positional" >> "$FAKE_GH/writes"
    ;;
  *)
    echo "fake gh: unexpected call: $group $action" >&2
    exit 97
    ;;
esac
FAKE
chmod +x "$work/bin/gh"

fail() { echo "FAIL: $1" >&2; exit 1; }
# start <case> <state json>: an empty write log and the given repository state.
start() {
  export FAKE_GH="$work/$1"
  mkdir -p "$FAKE_GH"
  echo "$2" > "$FAKE_GH/state.json"
  : > "$FAKE_GH/writes"
}
setup() { (cd "$work/project" && PATH="$work/bin:$PATH" make github-setup); }
writes() { wc -l < "$FAKE_GH/writes" | tr -d ' '; }
state() { jq -c "$1" "$FAKE_GH/state.json"; }

echo "==> an empty repository"
start empty '{"labels": [], "issues": []}'
setup
expected='["approved","level:demanding","level:light","level:standard","parked","queue"]'
[ "$(state '.labels | sort')" = "$expected" ] || fail "labels after the first run: $(state .labels)"
queue='[{"number":1,"title":"Queue","labels":["queue"],"state":"open","isPinned":true}]'
[ "$(state .issues)" = "$queue" ] || fail "issues after the first run: $(state .issues)"
[ "$(writes)" = 8 ] || fail "expected 8 writes (6 labels, 1 issue, 1 pin), got $(writes)"

echo "==> a second run"
setup
[ "$(writes)" = 8 ] || fail "the second run wrote to GitHub: $(tail -n +9 "$FAKE_GH/writes")"

echo "==> a repository that already has a label and an unpinned queue issue"
start existing '{"labels": ["approved", "bug"], "issues": [
  {"number": 4, "title": "Old", "labels": ["queue"], "state": "closed", "isPinned": false},
  {"number": 7, "title": "My queue", "labels": ["queue"], "state": "open", "isPinned": false}]}'
setup
[ "$(writes)" = 6 ] || fail "expected 6 writes (5 labels, 1 pin), got: $(cat "$FAKE_GH/writes")"
[ "$(state '.issues | length')" = 2 ] || fail "a second queue issue was created"
[ "$(state '.issues[1] | [.title, .isPinned]')" = '["My queue",true]' ] || fail "issue 7: $(state '.issues[1]')"

echo "==> three issues are pinned already"
start full '{"labels": [], "issues": [
  {"number": 1, "title": "A", "labels": [], "state": "open", "isPinned": true},
  {"number": 2, "title": "B", "labels": [], "state": "open", "isPinned": true},
  {"number": 3, "title": "C", "labels": [], "state": "open", "isPinned": true}]}'
if output=$(setup 2>&1); then fail "the set-up passed although the queue issue could not be pinned"; fi
grep -q "unpin one" <<<"$output" || fail "no advice when pinning fails: $output"

echo "==> the issue form and the write-an-issue skill name the same sections"
cd "$work/project"
form=$(sed -n 's/^      label: //p' .github/ISSUE_TEMPLATE/task.yml)
skill=$(sed -n 's/^   ### //p' .agents/skills/write-an-issue/SKILL.md)
[ -n "$form" ] || fail "no sections found in .github/ISSUE_TEMPLATE/task.yml"
[ "$form" = "$skill" ] || fail "sections differ.
form:
$form
skill:
$skill"

echo "==> the GitHub set-up and the issue sections passed."
