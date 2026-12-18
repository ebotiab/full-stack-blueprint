# full-stack-blueprint

A Copier template that generates a web project: FastAPI + asyncpg API, optional Vite + React
visor, optional PostgreSQL, and the deploy files of one target (Render, FastAPI Cloud, Railway or
Vercel). People start with the [README](README.md) and the
[documentation site](https://ebotiab.github.io/full-stack-blueprint/); this file is for coding
agents working on or with the template. Everything here is in English: code, docs, commit messages and pull requests.

**Design principle.** The template is built for development led by coding agents: the developer
directs and an agent such as Claude Code or Codex writes most of the code. Keep every change in
that spirit: explicit code an agent can read and verify over abstraction that saves a person typing
(hence asyncpg and plain SQL migrations, no ORM), commands that never prompt and end with a
reliable exit code, and contracts the CI checks (types, OpenAPI schema, generated client). The README section
"Built for development with coding agents" explains each choice.

## Using the template (generating or updating a project)

Follow the `new-project` skill (`.agents/skills/new-project/SKILL.md`): it covers generating
without prompts, the first `make setup` / `make check`, `copier update`, and the manual steps
that remain per deploy target. Never create services on Render, FastAPI Cloud, Railway, Vercel,
Neon or Logfire without the user's explicit go-ahead.

## Where things are

- `copier.yml`: the questions. Every one has a default and a `help`, so `copier copy --defaults`
  never prompts. No `_tasks` (so `--trust` is never needed): set-up lives in the generated `Makefile`.
- `template/`: the generated project (`_subdirectory`). `.jinja` files are rendered; a name such
  as `{% if with_database %}db{% endif %}` makes a file or folder conditional (directories never
  carry the `.jinja` suffix; use single quotes inside names). `template/.claude/skills` is a
  symlink to `template/.agents/skills` (`_preserve_symlinks`). Next to the project's own skills,
  `template/.agents/skills/` holds relative symlinks to skills that dependencies ship
  (`../../backend/.venv/lib/python3.15/site-packages/<package>/.agents/skills/<name>`), broken
  until `make setup`; the generated `scripts/check-skills.sh` (in `make check`) checks them, and
  that Codex and Claude Code find the same instructions (`AGENTS.md`, `CLAUDE.md`'s `@AGENTS.md`,
  the `.claude/skills` link) and that the on-demand guides, `continue-work` skill and decision
  notes exist. Keep generated `AGENTS.md` under 12 KiB and at most 180 lines (checked by
  `scripts/check-combination.sh`), leaving space for the owner below Codex’s 32 KiB default.
  Add task-specific material to `template/.agents/guides/` or a skill. The CI's `update` job
  also checks this repository with `bash template/scripts/check-skills.sh .` and
  `bash template/scripts/check-file-names.sh .`.
  `template/.claude/settings.json` configures the generated cloud hook. `template/.mcp.json.jinja`
  and `template/.codex/` declare Logfire's MCP server for Claude Code and Codex.
- `includes/workflows/` shares the current-revision check before production deployments.
- `includes/readme/`: the sections of a project's documentation, as Jinja parts outside
  `template/` (so Copier never writes them). With `docs=markdown` the generated README includes
  them all; with `docs=zensical` the site's pages do, and the README stays short.
  `includes/README.md` has their rules.
- `scripts/check-combination.sh`: generates a project from the working tree and runs its
  `make setup` and `make check`; with `CLOUD_SESSION=1`, the path of a cloud coding session
  (the generated `scripts/cloud-setup.sh`, no Docker), which the CI runs in its own job. `scripts/check-update.sh`: checks that `copier update` applies a
  template change cleanly to a project that added its own make target, agent instructions and introduction. `scripts/check-name-lengths.sh`: generates the backend for every
  package-name length (1 to 58) and runs ruff on all of them.
  `scripts/check-project-metadata.py` checks custom package names and the generated project metadata.
  `scripts/check-worktree-databases.sh` exercises the database names of git worktrees, the
  Makefile's URLs and the `.env` that `db-up.sh` manages, against a fake `docker` it writes itself.
  `scripts/check-commit-style.py` checks both styles, saved answers, switching styles and updates
  from v0.10.0 (before the option); run it when changing commit guidance or the question.
  `scripts/check-github-setup.sh` runs the generated `make github-setup` against a fake `gh` and
  compares the sections of the issue form with those of the `write-an-issue` skill; run it when
  changing either, or `template/scripts/github-setup.sh`.
- `docs/` and `zensical.toml`: the documentation site for people, built by Zensical and published
  to GitHub Pages by `.github/workflows/docs.yml`. `guide/` walks through creating, deploying and
  updating a project; `concepts/` explains the way of working and the tools to readers without the
  background; `reference/` has what each option adds. `uvx zensical@0.1.4 serve` previews it
  (under `/full-stack-blueprint/`); `uvx zensical@0.1.4 build --strict` is what the CI runs.
- `.github/dependabot.yml`: weekly updates of the actions this repository's CI uses.
- `.github/workflows/ci.yml`: nine combinations that cover every value of every option, the
  name-length check, the update check (with the GitHub set-up check) and the cloud-session job.
- `.github/workflows/release.yml` and `.github/release.yml`: at every pushed tag, publish the
  GitHub Release; its notes open with the tag's message and list the pull requests merged since
  the previous version.
- `.github/workflows/update-example.yml` and `scripts/update-example.sh`: at every pushed tag,
  update the example project the README links to and open a pull request there. Nothing to do by
  hand unless the run fails: the example has a public demo of its own on top of the template's
  files, and a release that rewrites the same lines leaves conflicts a person resolves
  (`docs/reference/working-on-the-template.md`, "When the example's update stops"). The
  workflow's first comment explains its token.
- `.agents/skills/`: this repository's skills (`.claude/skills` links here).
  `.claude/settings.json` turns off Claude Code plugins this repository does not use.

## Rules for changing the template

- **Generated code must pass its own checks** for every combination: ruff format and lint, pyright
  and ty, pytest, oxfmt, oxlint, tsc, Vitest, build, Playwright. Watch Jinja whitespace
  (`{%- … %}` / `{% … -%}`) and line length: a long project name must not push a rendered line past
  100 characters (the CI has a combination with the longest name, 58 characters, the limit in
  `copier.yml`). Any length up to it matters too: ruff format rewraps a line just over 100
  characters when it fits once wrapped (the CI's name-length check tries them all). Prefer code
  whose line length does not depend on answers: an f-string over a constant such as `PREFIX`
  instead of the answer written into the line. oxfmt rewraps the visor's HTML as well, and joins a
  pre-wrapped element back when it fits: an HTML line that must hold an answer goes after a
  `<!-- prettier-ignore -->` comment, as in `index.html` (the CI has a long description).
- **Before a pull request**, run `scripts/check-combination.sh` for the combinations your change
  touches (at least the defaults), `scripts/check-update.sh` when you change file layout, and
  `scripts/check-name-lengths.sh` when you change a Python line that contains an answer.
  They take a few minutes each: run them in the background, once, at the end. The CI's `update`
  job also runs the fast scripts, which need only git and Copier: run
  `scripts/check-worktree-databases.sh` when you change `template/scripts/db-up.sh`, `db-name.sh`
  or the Makefile's database variables (it fakes Docker: a new `docker` call in `db-up.sh` needs
  an answer in that fake), and `scripts/check-commit-style.py` and `scripts/check-github-setup.sh`
  when you change what their descriptions above name. The path without Docker
  (`scripts/cloud-setup.sh`, that branch of `db-up.sh` and `doctor.sh`) only runs in the CI's
  `cloud-session` job, which is not a required check: look at it before merging such a change.
- **What belongs to the project.** A generated project writes its own make targets in
  `project.mk` (`_skip_if_exists` in `copier.yml`: created once, so a later change to
  `template/project.mk.jinja` reaches new projects only) and its own text between the lines
  `<!-- project:start -->` and `<!-- project:end -->` of `AGENTS.md` and `README.md`. Never put
  anything between those markers in the template, and keep a blank line between them and the
  template's text: that is what lets `copier update` merge without conflicts. Anything else the
  template must leave to a project gets one of these places, not a new mechanism;
  `scripts/check-update.sh` covers them, so run it when you change the lines around them.
- **Library skills.** Link a skill a dependency ships (a relative symlink as above; a
  conditional name such as `{% if agent == 'x' %}name{% endif %}` works) only when its whole
  purpose fits every project that gets the link: not `logfire-setup`, `logfire-infrastructure`
  or `migrating-*`. Where its advice differs from the project's conventions, name the difference
  in the generated `.agents/guides/libraries.md`, linked from `AGENTS.md`. Skills that
  live only in other repositories are listed in the generated README, never copied or fetched.
- **A new option or value** goes into at least one row of the CI matrix, the README's table and
  `docs/reference/options.md` (with `docs/choosing-your-options.md` when it is a decision).
- **Documentation.** The README stays short and links to the site; explanations live in `docs/`,
  written for a reader who has not seen the code. When a change alters what a page says, update
  the page in the same pull request. A new page is listed under `nav` in `zensical.toml`. Keep
  `docs/choosing-your-options.md` and `docs/commit-style.md` readable on GitHub too (plain
  Markdown, no admonitions): generated projects link to them there.
- **Nothing from any particular project** (domain names, data, people) enters the template.
- **Versions.** Python dependencies use lower bounds in `pyproject.toml.jinja` except ty, pinned
  exactly so VS Code and CI share a diagnostic version. Keep the temporary FastAPI upper
  bound until the instrumented startup test passes on a newer release. See
  `docs/reference/engineering-review.md` for the reproduction. The visor's dependencies use
  caret ranges except `oxfmt` (exact: beta formatter), `oxlint-tsgolint` (tilde: its version
  follows TypeScript's, 7.0.x with TypeScript 7.0) and `openapi-typescript`, run with `npx` at
  an exact version because it needs TypeScript 5's compiler API and the project uses TypeScript 7.
  Generated projects only install releases that are at least 7 days old (uv `exclude-newer`, npm
  `min-release-age`, Dependabot `cooldown`): a new lower bound or range must name a version
  published at least a week ago, or `make setup` cannot lock.
  GitHub Actions are pinned to a commit with the release in a comment (`uses: owner/action@<sha>
  # vX.Y.Z`), here and in the generated workflows. Dependabot updates this repository's CI
  (`.github/dependabot.yml`); make the same change in `template/.github/workflows/*.jinja`.
  Check the current docs of a platform before changing its deploy files; Railway's
  `railway.json` is deprecated (cutoff 2026-12-01), hence `.railway/railway.ts`.
- **Planned default change.** `api_deploy` becomes
  `fastapi_cloud` when it has a confirmed EU region, a Dockerfile or pre-start command
  and available rollbacks. Usage pricing is published. Update `copier.yml` and the section
  "Defaults and versions that will change" of `docs/reference/options.md`.
  Use Python 3.15. Hold PostgreSQL 19 until its first minor release and Neon offer it. The
  same section lists where versions are written. openapi-typescript (maintenance mode)
  gives way to openapi-typesafe at its 1.0, with `openapi-fetch` and, in `visor=app`,
  `openapi-react-query`; that section says how.
- **Pull requests**: small, one task each, a description with what, why, what to review and which
  checks ran; `gh pr merge --squash --auto` once complete (if the CI already passed, `--auto`
  refuses with "clean status": use `gh pr merge --squash`).
- **Releases** are annotated git tags (`vX.Y.Z`) on main, pushed after the merge: `copier update`
  takes the latest one by default, and the push publishes the release notes and updates the
  example (look at that run afterwards: it fails when the example needs a hand). The tag's message opens the notes: one or two sentences on what changes for a project
  that updates, naming any new default it would take and the `--data` that keeps the old behavior.
