---
name: new-project
description: Generate a new project from the full-stack-blueprint Copier template without prompts, get it to a passing `make check`, update an existing project with `copier update`, and list the manual deploy steps that remain for its target. Use it when asked to start, scaffold or bootstrap a project with this stack, or to bring a generated project up to date with the template.
---

# New project from full-stack-blueprint

The options and their defaults are in the README ("Options and defaults"); `copier.yml` has the
`help` of each. Ask the user only what the request does not settle and has no sensible default:
usually the project name, whether it needs the visor and the database, the deploy target, and
the region of their Logfire account when it is not the EU one.

## Generate

1. Make sure Copier is installed: `uv tool install copier` (9.8 or newer, which `copier.yml`
   requires: it validates the derived names under `--defaults`, and a question without a default
   fails instead of hanging; every question here has one).
2. Generate without prompts, overriding only what differs from the defaults:

   ```bash
   copier copy --defaults \
     --data project_name="Bus Stops" \
     --data github_repo=owner/bus-stops \
     --data api_deploy=render \
     gh:ebotiab/full-stack-blueprint ~/path/bus-stops
   ```

   Start with `--data with_frontend=false` for a Python API. Add `--data with_database=false`
   for a stateless service. Leave `agent=none` for coding with AI. Enable `agent=pydantic_ai`
   only if the product calls a model. Keep ty as the single default type checker.
   Use a local path to the template instead of `gh:…` when working from a checkout, and add
   `--vcs-ref HEAD` to use its latest commit instead of its latest tag. Never pass `--trust`:
   the template does not need it.
   `commit_style=gitmoji` is the default for commit subjects, PR titles and squash subjects.
   Add `--data commit_style=plain` when the user wants messages without emojis. Copier saves
   the choice in `.copier-answers.yml`; the generated `AGENTS.md` is the source of truth.
   Add `--data docs=zensical` when the user wants a documentation website: it generates `docs/`,
   `zensical.toml` and a workflow that publishes to GitHub Pages (turning Pages on is a manual
   step; never do it without the user's go-ahead). The default, `markdown`, is the README alone.
3. Commit the generated files before anything else (Copier's updates rely on git history):
   `git init -b main && git add -A && git commit -m "✨ Generate from full-stack-blueprint"`.
   With `commit_style=plain`, use `Generate from full-stack-blueprint` instead.
4. Run `make context` and `make doctor`. If it fails, it prints how to fix each missing tool; tell the user when a fix
   needs them (installing Docker, starting Docker Desktop).
5. `make setup`, then `make check` (a few minutes: run it in the background if you can). Both end
   with a summary; everything must say `ok`.
6. Commit `backend/uv.lock` and `backend/openapi.json`. With a browser client include
   `frontend/package-lock.json` and `frontend/src/api/schema.d.ts`. Use the generated commit style.
7. If the user wants it on GitHub, create the repository (ask public or private). Before the
   first push to a public one, make sure the user chose the email address it publishes: every
   commit carries its author's, and a push makes it public for good. If `git config --local
   user.email` is empty (nobody chose for this project yet) and `git config user.email` is not the
   account's noreply address, `gh api user --jq '"\(.id)+\(.login)@users.noreply.github.com"'`,
   ask the user which of the two to publish. Set the answer in the project only (`git config
   user.email <address>`, never `--global`), and when the commits made so far carry the other
   one, re-author them before pushing (they are not public yet):
   `git rebase --root --exec 'git commit --amend --no-edit --reset-author'`.
   Push only when authorized. Protect `main` with required checks (`Backend` and `Frontend`).
   Auto-merge is optional. Ask before changing repository settings unless already authorized.
   With permission, `make github-setup` creates the labels and the pinned queue issue that agents work from
   (it only adds what is missing).

From here the project's own `AGENTS.md` and skills (`ship-a-change`, `change-the-api`,
`write-an-issue`, `take-the-next-issue`, `continue-work`, `look-at-production`) apply.
Use `notes/` for lasting decisions. Obsidian is optional. Keep handoffs scoped to one task.
In a checkout with locks, run `UV_LOCKED=1 make bootstrap`. A cloud session prepares
itself through Claude’s remote hook or `bash scripts/cloud-setup.sh --force` in other
environments. Check the result. Keep production credentials outside coding sessions. Work left for later goes into issues that state
their level (`light`, `standard`, `demanding`) and when they are done; the user approves one with
the `approved` label, and a new session takes the next (the project's README, "Handing work to
agents").

## Update an existing project

1. In the project, `git status` must be clean.
2. Read the release notes from the project's version (`_commit` in `.copier-answers.yml`) to the
   latest: `gh release list --repo ebotiab/full-stack-blueprint`, then `gh release view vX.Y.Z`
   for each. They name any new default the project would take and the `--data` that keeps the old
   behavior; tell the user before taking one.
3. `copier update --defaults` (latest tagged template) or `copier update --defaults --vcs-ref=HEAD`
   (latest commit). To change an answer: add `--data key=value`.
   A saved `commit_style` survives later updates. Projects without that answer take the new
   `gitmoji` default; to preserve their previous plain messages, add `--data commit_style=plain`
   on the first update. The same flag switches an existing project to plain; use
   `--data commit_style=gitmoji` to switch back. Commit the answers and instructions together.
   These choices affect future messages only; never rewrite historical commits.
4. Look for conflict markers (`git grep -nE '^(<<<<<<<|>>>>>>>)'`) and `*.rej` files; resolve them
   keeping the project's own changes. The project's own make targets belong in `project.mk` and
   its own text between the lines `<!-- project:start -->` and `<!-- project:end -->` of
   `AGENTS.md` and `README.md`: updates never conflict there. A project generated before those
   places existed gets them on this update; move what it had added to the `Makefile` and to those
   two files into them, in the same pull request.
5. Run `make setup && make check` with Python 3.15. Review the dependency and contract diffs.
   Open a pull request if authorized. The `approved` label alone covers implementation only.

## Manual steps that remain (tell the user; do not do them without their go-ahead)

Every target:

- **Logfire**, which is how the agent sees production: a project in the account's region (ask
  which, EU or US, before generating: `--data logfire_region=us`; it cannot change later); a
  write token as `LOGFIRE_TOKEN` where the API runs; a read token in
  `~/.config/<slug>/logfire-read-token` for `obs status`; with a visor, a frontend application
  and regional URL as `VITE_LOGFIRE_TOKEN` and `VITE_LOGFIRE_BASE_URL` in Vercel. The project
  declares Logfire's MCP server: the user signs in once (`/mcp` in Claude Code, `codex mcp login
  logfire` in Codex).
- **Neon** (with a database): a project in an EU region; the direct connection string as
  `DATABASE_URL` (the pooled `-pooler` one on Vercel).
  Supabase also works as PostgreSQL. For a Python-only boundary disable its Data API before
  migrating and use direct or session connections for migrations. Isolate preview data.
- **GitHub** requires branch protection with `Backend` and `Frontend` for the documented workflow.

Per `api_deploy`:

- `render`: Render → New → Blueprint → the repository; fill `DATABASE_URL` and `LOGFIRE_TOKEN`.
- `fastapi_cloud`: in `backend/`, `uv run fastapi login`, a first `uv run fastapi deploy`,
  `uv run fastapi cloud setup-ci --secrets-only`, and `uv run fastapi cloud env set --secret …` for
  `DATABASE_URL` and `LOGFIRE_TOKEN` (plus `<PREFIX>ENVIRONMENT=production`).
- `railway`: `npm install --prefix .railway`, `railway login`, `railway link`,
  `railway config plan`, `railway config apply`; in the dashboard: `DATABASE_URL`,
  `LOGFIRE_TOKEN`, a public domain, "Wait for CI".
- `vercel`: import the repository (root directory = repository root); `DATABASE_URL` (pooled) and
  `LOGFIRE_TOKEN` as environment variables; with a database also the GitHub secrets of
  `deploy.yml`: `DATABASE_URL` (direct), `VERCEL_TOKEN`, `VERCEL_ORG_ID`, `VERCEL_PROJECT_ID`.

With a visor and a non-Vercel API: import the repository in Vercel with root directory `frontend`,
and check the API URL in `frontend/vercel.json` once the API has its real address.
