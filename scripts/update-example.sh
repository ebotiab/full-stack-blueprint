#!/usr/bin/env bash
# Bring a checkout of the example project (the one the README links to) up to date with this
# template: `copier update` to a version of the template (the workflow passes the release's tag;
# the default is the latest commit), then regenerate what `make setup` generates and the project
# commits (lockfiles, OpenAPI schema, API types).
#
#   scripts/update-example.sh <checkout-of-the-example> [template-ref]
#
# The checkout must be clean. The script changes files and commits nothing: the caller looks at
# `git status` and decides what to do (.github/workflows/update-example.yml opens a pull request).
#
# The example is not only generated: it has a public demo of its own, written on top of the
# template's files. A release that rewrites lines the demo also changed leaves conflicts; the
# script then names the files, says what is left to do and exits 1, with the conflicts still in
# the checkout for a person to resolve (docs/reference/working-on-the-template.md, "When the
# example's update stops").
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "usage: $0 <checkout-of-the-example> [template-ref]" >&2
  exit 2
fi
project=$1
ref=${2:-HEAD}
# The example takes every default answer except three: it shows the optional sign-in, the agent
# and the documentation site, which projects do not get by default. Passed on every update so
# that the answers cannot drift. ui is passed too: the example recorded `css` before `tailwind`
# became the default, and a recorded answer wins.
example_data=(--data auth=sessions --data agent=pydantic_ai --data docs=zensical --data ui=tailwind)

cd "$project"
if [ -n "$(git status --porcelain)" ]; then
  echo "$project has uncommitted changes: commit or discard them first." >&2
  exit 2
fi

echo "==> copier update --defaults --vcs-ref=$ref ${example_data[*]}"
copier update --defaults --vcs-ref="$ref" "${example_data[@]}"

# Copier leaves a conflict as inline markers or as a .rej file: lines that this release rewrote
# and the example's own code had changed too. Choosing between them takes a person.
conflicts=$(
  git grep -lE '^(<<<<<<<|>>>>>>>) ' -- . || true
  git ls-files --others --exclude-standard -- '*.rej'
)
if [ -n "$conflicts" ]; then
  if [ "${GITHUB_ACTIONS:-}" = true ]; then
    # One line: the annotation a failed run shows at its top.
    files=$(echo "$conflicts" | paste -sd ' ' -)
    where="docs/reference/working-on-the-template.md (\"When the example's update stops\")"
    echo "::error title=The example needs a person::copier update to $ref left conflicts in:" \
      "$files. The example stays on its previous version until someone resolves them: $where."
  fi
  {
    echo
    echo "copier update to $ref left conflicts where the example has code of its own:"
    echo
    while IFS= read -r file; do echo "  $file"; done <<<"$conflicts"
    echo
    echo "They are in $PWD, uncommitted. What is left to do there:"
    echo
    echo "  1. In each file, keep the template's new lines and put the example's own code back."
    echo "  2. (cd backend && uv sync) && (cd frontend && npm install) && make types"
    echo "  3. make check, then a pull request in the example's repository."
    echo
    echo "docs/reference/working-on-the-template.md (\"When the example's update stops\") has more."
  } >&2
  exit 1
fi

if [ -z "$(git status --porcelain)" ]; then
  echo "==> The example is already up to date."
  exit 0
fi

echo "==> Lockfiles and generated API files"
(cd backend && uv sync)
(cd frontend && npm install)
make types

echo "==> Changed:"
git status --short
