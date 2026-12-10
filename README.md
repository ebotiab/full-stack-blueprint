<div align="center">

# full-stack-blueprint

**A Python + React web project, ready in minutes and built for coding agents.**

FastAPI · PostgreSQL · React · TypeScript, with tests, CI and deploy config included.

**[📖 Read the documentation](https://ebotiab.github.io/full-stack-blueprint/)**

[![CI](https://github.com/ebotiab/full-stack-blueprint/actions/workflows/ci.yml/badge.svg)](https://github.com/ebotiab/full-stack-blueprint/actions/workflows/ci.yml)
[![Latest release](https://img.shields.io/github/v/release/ebotiab/full-stack-blueprint?sort=semver)](https://github.com/ebotiab/full-stack-blueprint/releases)
[![Copier](https://img.shields.io/endpoint?url=https://raw.githubusercontent.com/copier-org/copier/master/img/badge/badge-grayscale-inverted-border-orange.json)](https://github.com/copier-org/copier)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](LICENSE)

</div>

> [!TIP]
> **See the result before you start.**
> [**full-stack-blueprint-example**](https://github.com/ebotiab/full-stack-blueprint-example) is a
> project generated from this template with sign-in, an agent and a documentation site
> (`auth=sessions`, `agent=pydantic_ai`, `docs=zensical`). Its saved `type_checker=pyright`
> keeps Pyright required in CI. It is updated at every release. It also has a public demo of its
> own (a chat and a visitor account), which a new project does not get. Browse its code, its
> README and its passing CI to see what you will start from.

## At a glance

| Part | What you get |
| --- | --- |
| 🐍 **API** | FastAPI on Python 3.14, plain SQL with asyncpg, SQL migrations and a small CLI |
| ⚛️ **Visor** *(optional)* | React 19, Vite and TypeScript, with a client typed from the API |
| 🐘 **Database** *(optional)* | PostgreSQL 18 in Docker on your computer, Neon in production |
| ✅ **Checks** | Format, lint, types, tests against a real database and browser tests, all in one `make check` |
| 🚀 **Deploy** | Render (default), FastAPI Cloud, Railway or Vercel for the API; Vercel for the visor |
| 🤖 **Agents** | An `AGENTS.md`, skills and commands that never ask, for Claude Code, Codex, Cursor… |

## Quick start

You need [uv](https://docs.astral.sh/uv/), [Node 26](https://nodejs.org) and
[Docker Desktop](https://docs.docker.com/get-docker/) running. First time setting up a computer?
Follow the [step-by-step guide](https://ebotiab.github.io/full-stack-blueprint/guide/step-by-step/) instead.

```bash
uv tool install copier                              # once per computer
copier copy gh:ebotiab/full-stack-blueprint my-app  # Enter keeps each default
cd my-app
git init -b main && git add -A && git commit -m "✨ Generate from full-stack-blueprint"
make setup   # dependencies, database, migrations, API types
make dev     # API on :8000, visor on :5173
```

Open http://localhost:5173: the app is running. `make check` runs everything the CI runs.
The commit examples use the default `commit_style=gitmoji`. Choose `--data commit_style=plain`
when generating to omit emojis from commit subjects, PR titles and squash subjects; omit the
emoji in these examples too. See [Commit style](#commit-style).

## How it fits together

What runs:

```mermaid
flowchart LR
    browser(["Browser"])
    subgraph project["Your project"]
        visor["Visor<br/>React · Vite · TypeScript"]
        api["API<br/>FastAPI · asyncpg"]
        db[("PostgreSQL")]
    end
    logfire["Logfire<br/>traces and errors"]
    browser --> visor
    visor -- "/api, typed client" --> api
    api -- "plain SQL" --> db
    visor -.-> logfire
    api -.-> logfire
```

How a change reaches production:

```mermaid
flowchart LR
    ask["You ask<br/>for a change"] --> agent["The agent writes code<br/>and tests, then runs<br/>make check"]
    agent --> pr["Pull request:<br/>CI runs the<br/>same checks"]
    pr --> deploy["Auto-merge<br/>into main,<br/>then deploy"]
    deploy --> obs["obs status<br/>confirms it<br/>in Logfire"]
```

## Built for development with coding agents

You direct, the AI works. Every choice follows from that:
code an agent can read and verify beats abstraction that saves a person typing, and every check
gives a clear verdict the agent can act on without asking.

| Choice | Why it helps |
| --- | --- |
| **SQL, no ORM** | Queries are plain SQL run with asyncpg, next to the code that uses them, and a schema change is a numbered `.sql` file. An ORM saves people from writing SQL; for an agent that work is cheap, while an ORM adds a second language and queries generated out of sight. |
| **Contracts that machines check** | Types on both sides, an OpenAPI schema committed with the code, TypeScript types generated from it and tests against a real PostgreSQL. When any of them drifts the CI fails, so a mistake shows up as a failed check instead of a bug in production. |
| **Commands that never ask** | Every `make` target runs without prompts and ends with a reliable exit code and a summary of what passed and failed. |
| **Instructions in the repository** | Each project has an `AGENTS.md` (Claude Code reads it through `CLAUDE.md`; Codex, Cursor and others read it directly), skills for its usual tasks, such as changing the API or shipping a change, and links to the skills that FastAPI, Typer and Logfire ship in their packages, so the agent follows the versions the project has installed. |
| **Issues that say how much model they need** | Work is written as GitHub issues for agents, and each one states a level (`light`, `standard`, `demanding`) that `AGENTS.md` maps to a model tier and effort. The most capable model goes where a mistake is expensive, lighter ones do the rest, and the same checks guard every level. |
| **A way of working that every session can read** | Each task runs in a new session that has seen no earlier conversation, so the project's `AGENTS.md` says how work flows: issues with checkable "Done when" criteria, a label that means you approved one, what the agent decides alone and records in the pull request, the short list it asks first, and when it stops and reports. `make github-setup` creates the labels and the pinned queue issue, and the `take-the-next-issue` skill is the whole prompt of a session that works from it, started by you or by a schedule. |
| **Cloud sessions that prepare themselves** | A session in a cloud container has no running Docker, an older npm and no way to download Playwright's browser. A hook in the repository runs `scripts/cloud-setup.sh` there: the image's PostgreSQL on the project's port, the installed Chrome for the browser tests, then `make setup`. `make check` then means the same in the cloud as on your computer, and the CI runs that path so it does not rot. |
| **Worktrees that run side by side** | Agents often work in several git worktrees of one project at once. They share the project's one local PostgreSQL, each worktree with its own databases, and the browser tests take a free port, so their `make setup` and `make check` runs never collide. |
| **Production the agent can see** | Logfire is the agent's window into production. The project declares Logfire's MCP server for Claude Code and Codex in the region you choose, and a `look-at-production` skill says what to ask: is the commit I merged live and clean, what is failing, what is slow, what did the browser report. `obs status` answers the first from a terminal, with an exit code. A task ends when production confirms it. |

New to working this way? [Developing with coding agents](https://ebotiab.github.io/full-stack-blueprint/concepts/coding-agents/) explains
each practice from the start, [Contracts that machines check](https://ebotiab.github.io/full-stack-blueprint/concepts/contracts/) the
checks, and [Why these tools](https://ebotiab.github.io/full-stack-blueprint/concepts/why-these-tools/) what every tool is for.

## What's inside

A project generated with the defaults, here called `my-app`:

```text
my-app/
├── AGENTS.md              instructions for coding agents (CLAUDE.md points here)
├── Makefile               setup · dev · check · fmt · types · migrate …
├── project.mk             the project's own make targets; updates never touch it
├── .agents/skills/        agent skills: change the API, ship a change, write an issue, take
│                          the next issue, look at production, and links to the skills
│                          FastAPI, Typer and Logfire ship in their packages
├── .mcp.json, .codex/     Logfire's MCP server, declared for Claude Code and Codex
├── .claude/               the skills again (a link) and the hook that prepares a cloud session
├── scripts/               what the Makefile runs, and the set-up of a cloud session
├── backend/               the API
│   ├── src/my_app/
│   │   ├── api/           FastAPI app and routes
│   │   ├── db/            connection pool, migration runner, migrations/*.sql
│   │   ├── cli.py         migrate · openapi · obs status
│   │   └── settings.py    configuration from environment variables
│   ├── tests/             pytest, against a real PostgreSQL
│   └── openapi.json       the API contract, committed with the code
├── frontend/              the visor (optional)
│   ├── src/api/           client typed from openapi.json
│   └── e2e/               Playwright browser tests
├── docker-compose.yml     local PostgreSQL (optional)
├── render.yaml            deploy config for the chosen target
└── .github/               CI, Dependabot and the issue form
```

[What's inside](https://ebotiab.github.io/full-stack-blueprint/reference/whats-inside/) describes the full stack piece by piece.

## Guides

The [documentation](https://ebotiab.github.io/full-stack-blueprint/) has each of these as a page that is easy to follow:

| Guide | What it covers |
| --- | --- |
| [Create your project, step by step](https://ebotiab.github.io/full-stack-blueprint/guide/step-by-step/) | From an empty computer to a project that runs, lives on GitHub and passes its checks. |
| [Work with a coding agent](https://ebotiab.github.io/full-stack-blueprint/guide/work-with-an-agent/) | Your first change, handing work out as issues, what the agent decides and what it asks. |
| [Deploy](https://ebotiab.github.io/full-stack-blueprint/guide/deploy/) | The one-time accounts and secrets for each target. Nothing in the template creates cloud resources. |
| [Update a project](https://ebotiab.github.io/full-stack-blueprint/guide/update/) | Taking the template's improvements and changing an answer later. |
| [Common questions](https://ebotiab.github.io/full-stack-blueprint/guide/faq/) | What it costs, what you need to know, which coding agents work. |
| [If something fails](https://ebotiab.github.io/full-stack-blueprint/guide/troubleshooting/) | The usual symptoms and their fixes, by stage. |
| [Choosing your options](https://ebotiab.github.io/full-stack-blueprint/choosing-your-options/) | Recipes by kind of project, a decision tree and when each option pays off. |

## Options and defaults

Which answers suit which project: [Choosing your options](https://ebotiab.github.io/full-stack-blueprint/choosing-your-options/).

| Question | Default | Values |
| --- | --- | --- |
| `project_name` | `My Project` | one line of text |
| `project_slug` | from the name (`my-project`) | kebab-case: repository, CLI command, service names |
| `package_name` | from the slug (`my_project`) | Python package, at most 58 characters, excluding Python keywords and standard-library modules (`class`, `calendar`, `email`) |
| `env_prefix` | from the package (`MY_PROJECT_`) | prefix of the project's environment variables |
| `description` | `A FastAPI API with a React visor.` | one sentence |
| `github_repo` | `your-github-user/<slug>` | `owner/name`; used for links, Logfire and Railway |
| `commit_style` | `gitmoji` | `gitmoji` (one emoji + English summary), `plain` (English summary without emojis); commits, PR titles and squash subjects |
| `docs` | `markdown` | `markdown` (the README), `zensical` (also a documentation site in `docs/`, published to GitHub Pages) |
| `with_frontend` | `true` | include the visor |
| `ui` | `tailwind` | `tailwind` (Tailwind CSS 4), `css` (one plain stylesheet); asked only with a visor |
| `visor` | `page` | `page` (one page: the example in a single component), `app` (several screens: React Router, query hooks typed from the API schema, one cache policy); asked only with a visor |
| `interface_language` | `en` | the visor's language as a BCP 47 tag (`es`, `pt-BR`): `<html lang>` and how dates are formatted (`en` as `18 Nov 2026`); the strings to translate are in `frontend/src/text.ts`; asked only with a visor |
| `with_database` | `true` | include PostgreSQL |
| `postgres_port` | `5434` | host port of the local PostgreSQL (asked only with a database) |
| `auth` | `none` | `none`, `sessions` (own accounts in PostgreSQL; needs the database), `oidc` (an external provider's tokens) |
| `email` | `none` | `none`, `smtp` (any provider; Mailpit locally; password reset with `sessions`; needs the database) |
| `jobs` | `none` | `none`, `postgres` (queued and periodic background jobs in PostgreSQL; needs the database) |
| `agent` | `none` | `none`, `pydantic_ai` (an LLM agent behind `POST /api/agent`, built with Pydantic AI) |
| `logfire_region` | `eu` | `eu`, `us`: the region of your Logfire account, which cannot change later; sets the MCP server agents query |
| `type_checker` | `ty` | `ty`, `pyright` (required checker in CI) |
| `api_deploy` | `render` | `render`, `fastapi_cloud`, `railway`, `vercel` |
| `api_public_url` | the platform's usual URL | where the visor's `vercel.json` proxies `/api` (asked only with a visor and a non-Vercel API); also the address `obs status` asks while it waits for a deploy (`PRODUCTION_URL` in `obs.py`) |

What each option adds (sign-in, email, background jobs, the LLM agent, the documentation site),
what each deploy target generates and the defaults and versions that will change are in
[Options and defaults](https://ebotiab.github.io/full-stack-blueprint/reference/options/).

## Commit style

Generated projects default to `commit_style=gitmoji`: one emoji and an English summary, such as
`🐛 Reject expired sessions`, in commits, PR titles and squash subjects. `--data commit_style=plain`
uses the same summary without emojis. [Commit style](https://ebotiab.github.io/full-stack-blueprint/commit-style/) has the format, how to
switch an existing project and the research behind it.

## Update a project

Copier remembers the answers in the project's `.copier-answers.yml`. When the template improves,
read the [release notes](https://github.com/ebotiab/full-stack-blueprint/releases) from your
project's version to the latest, then:

```bash
cd my-project
git status                 # must be clean
copier update --defaults   # latest tagged release of the template
make setup && make check
```

Changing an answer is also an update: `copier update --defaults --data api_deploy=railway`.
[Update a project](https://ebotiab.github.io/full-stack-blueprint/guide/update/) explains conflicts, new questions and
which places are the project's alone (`project.mk` and a marked section of `AGENTS.md` and `README.md`), so that an update never conflicts there.

## Working on the template

The template lives in `template/` (`_subdirectory`); files ending in `.jinja` are rendered, and
names like `{% if with_frontend %}frontend{% endif %}` make whole files or folders conditional.

```bash
scripts/check-combination.sh /tmp/fsb-a                                  # defaults: make setup + make check
scripts/check-combination.sh /tmp/fsb-b --data api_deploy=railway --data type_checker=ty
scripts/check-update.sh /tmp/fsb-update                                  # copier update applies cleanly
python3 scripts/check-commit-style.py                                   # both styles, saved answers and legacy updates
scripts/check-name-lengths.sh /tmp/fsb-lengths                           # ruff for every name length
scripts/check-github-setup.sh /tmp/fsb-github                            # make github-setup against a fake gh
scripts/check-worktree-databases.sh /tmp/fsb-worktrees                   # worktree database names and .env, with a fake docker
CLOUD_SESSION=1 scripts/check-combination.sh /tmp/fsb-cloud              # the cloud-session path: CI or a throwaway container only
```

The CI (`.github/workflows/ci.yml`) runs eight combinations that cover every value of every option,
including default Gitmoji and plain messages and the US Logfire region in the
Vercel/no-database row and the documentation site in the Railway and API-only rows, plus the
name-length
and update checks (including commit-style persistence and the GitHub set-up) and the path of a
cloud coding session without Docker, on every pull request and every Monday: a new
release of a dependency can break new projects without any commit here.
Agents working on the template read [AGENTS.md](AGENTS.md).

The documentation site is the Markdown in `docs/`, built by [Zensical](https://zensical.org)
(`zensical.toml`): `uvx zensical@0.1.4 serve` previews it and `.github/workflows/docs.yml`
publishes it to GitHub Pages from `main`.

A release is an annotated tag (`vX.Y.Z`) on `main`, and pushing it runs two workflows.
`.github/workflows/release.yml` publishes the GitHub Release: its notes open with the tag's message
and list the pull requests merged since the previous version. `.github/workflows/update-example.yml`
runs `scripts/update-example.sh` on a checkout of the example project and opens a pull request
there, which merges itself when the example's CI passes. The script also passes the example's
non-default answers (`auth=sessions`, `agent=pydantic_ai`, `docs=zensical`, `type_checker=pyright`).
It needs the secret `EXAMPLE_REPO_TOKEN` (the workflow's first comment says which token).
The update workflow reads the example's saved `commit_style` for its commit, PR title and explicit
squash subject; a saved `plain` answer is respected. The example also has a public demo of its
own, so a release that rewrites the same lines leaves conflicts and the workflow fails:
[When the example's update stops](https://ebotiab.github.io/full-stack-blueprint/reference/working-on-the-template/#when-the-examples-update-stops)
says what to do then.

## License

[MIT](LICENSE). It covers the template itself; projects generated from it are yours to license as
you wish.
