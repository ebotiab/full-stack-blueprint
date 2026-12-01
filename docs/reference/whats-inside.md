# What's inside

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

## The stack, piece by piece

**API** (`backend/`)
:   Python 3.14 with uv and uv_build, FastAPI, asyncpg without an ORM and a small packaged SQL
    migration runner (idempotent, PostgreSQL advisory lock, checksums), pydantic-settings, a Typer
    CLI (`migrate`, `openapi`, `obs status`), Logfire (works without a token), pytest against a
    real PostgreSQL, ruff, and pyright or ty.

**Visor** (`frontend/`, optional)
:   Vite 8, React 19, TypeScript 7, Tailwind CSS 4 or plain CSS, a client typed from the API's
    OpenAPI schema (`openapi-typescript` + `openapi-fetch`), oxlint with type-aware rules, oxfmt,
    Vitest, Playwright, `@pydantic/logfire-browser` and Vercel Web Analytics.

**Database** (optional)
:   PostgreSQL 18 in docker-compose for development; Neon in production.

**Deploy**
:   The API on Render (default), FastAPI Cloud, Railway or Vercel; the visor on Vercel. Only the
    chosen target's files are generated, in an EU region wherever the platform has one.

**Repository**
:   A CI that skips the half a pull request does not touch and fails when the OpenAPI schema or
    the generated types are stale, workflows audited by zizmor, grouped Dependabot updates that
    only touch the lockfiles while the version ranges allow it (so they do not conflict with
    `copier update`), a 7-day wait before any new release is installed (Dependabot, uv, npm), and
    VS Code settings that match the checks.

**For coding agents**
:   An `AGENTS.md` with the layout, the commands and the way of working; skills for the usual
    tasks (changing the API, shipping a change, writing an issue, taking the next approved one,
    looking at production); a `make check` step that rejects file names differing only in case
    (one file on macOS and Windows, two on Linux); an issue form, labels and a queue on GitHub
    (`make github-setup`);
    Logfire's MCP server declared for Claude Code and Codex, so the agent can query production;
    and a hook that prepares a cloud session, where there is no Docker.
    [Work with a coding agent](../guide/work-with-an-agent.md) shows them in use.

**Optional parts**
:   Sign-in (`auth`), outgoing email (`email`), background jobs (`jobs`), an LLM agent (`agent`)
    and a documentation site (`docs`). [Options and defaults](options.md) says what each adds.

What each of these tools is, and why it was chosen, is in
[Why these tools](../concepts/why-these-tools.md).

## The commands

Every project has one `Makefile` target per task. None asks for input, and each ends with a
reliable exit code.

| Command | What it does |
| --- | --- |
| `make doctor` | Checks the tools and says how to fix what is missing. |
| `make setup` | Installs dependencies, starts PostgreSQL, migrates and generates the API schema and types. Safe to repeat. |
| `make dev` | Runs the API on :8000 and the visor on :5173 with reload. |
| `make check` | Everything the CI checks. |
| `make test` | pytest and Vitest; `make e2e` runs Playwright. |
| `make fmt` | Formats and auto-fixes the code. |
| `make types` | Regenerates the OpenAPI schema and the visor's API types after an API change. |
| `make migrate` | Applies new migrations to the local database. |
| `make github-setup` | Creates the labels and the queue issue that agents work from. |
| `make help` | Lists every target. |
