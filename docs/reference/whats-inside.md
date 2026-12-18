# What's inside

The map of a project generated with the defaults. Here it is called `my-app`.

## The files

```text
my-app/
├── AGENTS.md              entry point for coding agents (CLAUDE.md imports it)
├── .agents/guides/        task-specific backend, frontend and operations notes
├── notes/                 durable project decisions in Markdown
├── README.md              the same ground, for people
├── Makefile               setup · dev · check · fmt · types · migrate …
├── project.mk             the project's own make targets; updates never touch it
├── .agents/skills/        agent skills: change the API, ship a change, write an issue, take
│                          the next issue, continue work, inspect production, and the skills
│                          FastAPI, Typer and Logfire ship in their packages
├── .mcp.json, .codex/     Logfire's MCP server, declared for Claude Code and Codex
├── .claude/               the skills again (a link) and the hook that prepares a cloud session
├── scripts/               what the Makefile runs, and the set-up of a cloud session
├── backend/               the API
│   ├── src/my_app/
│   │   ├── api/           FastAPI app (main.py) and routes (routes.py)
│   │   ├── db/            connection pool, migration runner, migrations/*.sql
│   │   ├── cli.py         migrate · openapi · obs status
│   │   ├── obs.py         production's status, read from Logfire
│   │   └── settings.py    configuration from environment variables
│   ├── tests/             pytest, against a real PostgreSQL
│   └── openapi.json       the API contract, committed with the code
├── frontend/              the visor (optional)
│   ├── src/App.tsx        the page
│   ├── src/api/           client typed from openapi.json
│   ├── src/text.ts        everything the visor says, in one file
│   └── e2e/               Playwright browser tests, and the helper that answers /api
├── docker-compose.yml     local PostgreSQL (optional)
├── render.yaml            deploy config for the chosen target
├── .copier-answers.yml    your answers; only `copier update` changes it
└── .github/               CI, Dependabot and the issue form
```

## Follow one request

A new project has one example, from the screen to the table. It shows where each kind of code
goes. Replace it with your first feature.

```mermaid
flowchart TD
    page["frontend/src/App.tsx<br/>the page lists the messages"]
    client["frontend/src/api/client.ts<br/>the typed client"]
    route["backend/src/my_app/api/routes.py<br/>the route GET /api/messages"]
    table[("PostgreSQL<br/>the table messages")]
    migration["backend/src/my_app/db/migrations/0001_initial.sql<br/>creates the table"]
    page -- "api.GET('/api/messages')" --> client
    client -- "/api" --> route
    route -- "plain SQL" --> table
    migration -. "make migrate" .-> table
```

The same path has a test at each end: `backend/tests/test_messages.py` for the route, against
the real database, and `frontend/e2e/home.spec.ts` for the page, in a real browser.

With `visor=app` the example is two screens, a list with a form and one message at its own
address, and `App.tsx` is the table of screens.
[What `visor: app` adds](options.md#what-visor-app-adds) has the map.

## The parts

| Part | Where | What it has |
| --- | --- | --- |
| **API** | `backend/` | Python 3.15 with uv, FastAPI, asyncpg without an ORM, a small SQL migration runner, pydantic-settings, a Typer CLI, Logfire, pytest against a real PostgreSQL, ruff, and pyright or ty. |
| **Visor** *(optional)* | `frontend/` | Vite 8, React 19, TypeScript 7, Tailwind CSS 4 or plain CSS, a client typed from the API's schema, oxlint, oxfmt, Vitest, Playwright, browser errors sent to Logfire, and Vercel Web Analytics. With `visor=app`, also React Router 8 and TanStack Query 5, with hooks typed from the same schema. |
| **Database** *(optional)* | `docker-compose.yml` | PostgreSQL 18 in Docker for development. Neon in production. |
| **Deploy** | `render.yaml` and others | The API on Render (default), FastAPI Cloud, Railway or Vercel. The visor on Vercel. Only the chosen target's files are generated, in an EU region wherever the platform has one. |
| **Optional parts** | | Sign-in (`auth`), outgoing email (`email`), background jobs (`jobs`), an LLM agent (`agent`) and a documentation site (`docs`). [Options and defaults](options.md) says what each adds. |

[Why these tools](../concepts/why-these-tools.md) says what each tool is and why it was chosen.

### What the repository does for you

- **A CI in two halves.** It skips the half a pull request cannot affect. It fails when the
  OpenAPI schema or the generated types are stale.
- **Workflows audited** by zizmor, on every check.
- **Weekly dependency updates** from Dependabot, grouped. They only touch the lockfiles while
  the version ranges allow it, so they do not conflict with `copier update`.
- **A 7-day wait** before any new release is installed, by Dependabot, uv and npm.
- **VS Code settings** that match the checks.

### What it has for coding agents

- **`AGENTS.md`**: the layout, the commands and the way of working.
- **Skills** for the usual tasks: changing the API, shipping a change, writing an issue, taking
  the next approved one, resuming a task and looking at production.
- **An issue form** (`.github/ISSUE_TEMPLATE/task.yml`), and **the labels and the queue** that
  `make github-setup` creates on GitHub.
- **Logfire's MCP server**, declared for Claude Code and Codex, so the agent can ask what
  production is doing.
- **A hook that prepares a cloud session**, where there is no Docker.
- **A check on file names**: `make check` rejects two names that differ only in case, which are
  one file on macOS and Windows and two on Linux.

[Work with a coding agent](../guide/work-with-an-agent.md) shows them in use.

## The commands

Every task has one `make` target. None asks for input, and each ends with a reliable exit code.

| Command | What it does |
| --- | --- |
| `make context` | Reports the branch, revision, package, local database name if present and changed paths. |
| `make bootstrap` | Prepares dependencies and local services, leaving generated contracts untouched. |
| `make check-python` | Runs Ruff, the selected checker and pytest without the database fixtures. |
| `make doctor` | Checks the tools and says how to fix what is missing. |
| `make setup` | Installs dependencies, starts PostgreSQL, migrates and generates the API schema and types. Safe to repeat. |
| `make dev` | Runs the API on :8000 and the visor on :5173. Both reload when you save. |
| `make check` | Everything the CI checks. `make check-backend` and `make check-frontend` run one half. |
| `make test` | pytest and Vitest. `make e2e` runs Playwright. |
| `make coverage` | Lists the backend lines that no test runs. A report to read, with no threshold. |
| `make fmt` | Formats and auto-fixes the code. |
| `make types` | Regenerates the OpenAPI schema and the visor's API types. Run it after an API change. |
| `make migrate` | Applies new migrations to the local database. |
| `make db-up`, `make db-down` | Starts and stops the local PostgreSQL. The other commands start it when they need it. |
| `make github-setup` | Creates the labels and the queue issue that agents work from. Once per repository. |
| `make help` | Lists every target, yours in `project.mk` included. |
