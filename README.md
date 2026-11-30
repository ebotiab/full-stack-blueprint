<div align="center">

# full-stack-blueprint

**A Python + React web project, ready in minutes and built for coding agents.**

FastAPI · PostgreSQL · React · TypeScript, with tests, CI and deploy config included.

[![CI](https://github.com/ebotiab/full-stack-blueprint/actions/workflows/ci.yml/badge.svg)](https://github.com/ebotiab/full-stack-blueprint/actions/workflows/ci.yml)
[![Latest release](https://img.shields.io/github/v/release/ebotiab/full-stack-blueprint?sort=semver)](https://github.com/ebotiab/full-stack-blueprint/releases)
[![Copier](https://img.shields.io/endpoint?url=https://raw.githubusercontent.com/copier-org/copier/master/img/badge/badge-grayscale-inverted-border-orange.json)](https://github.com/copier-org/copier)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](LICENSE)

</div>

> [!TIP]
> **See the result before you start.**
> [**full-stack-blueprint-example**](https://github.com/ebotiab/full-stack-blueprint-example) is a
> project generated from this template with every default answer except two, `auth=sessions` and
> `agent=pydantic_ai`, so that it also shows the optional sign-in and agent. It is updated at every release. Browse its
> code, its README and its passing CI to see exactly what you will get.

## At a glance

| Part | What you get |
| --- | --- |
| 🐍 **API** | FastAPI on Python 3.14, plain SQL with asyncpg, SQL migrations and a small CLI |
| ⚛️ **Visor** *(optional)* | React 19, Vite and TypeScript, with a client typed from the API |
| 🐘 **Database** *(optional)* | PostgreSQL 18 in Docker on your machine, Neon in production |
| ✅ **Checks** | Format, lint, types, tests against a real database and browser tests, all in one `make check` |
| 🚀 **Deploy** | Render (default), FastAPI Cloud, Railway or Vercel for the API; Vercel for the visor |
| 🤖 **Agents** | An `AGENTS.md`, skills and commands that never ask, for Claude Code, Codex, Cursor… |

## Quick start

You need [uv](https://docs.astral.sh/uv/), [Node 26](https://nodejs.org) and
[Docker Desktop](https://docs.docker.com/get-docker/) running. First time setting up a computer?
Follow the [step-by-step guide](#create-your-project-step-by-step) instead.

```bash
uv tool install copier                              # once per computer
copier copy gh:ebotiab/full-stack-blueprint my-app  # Enter keeps each default
cd my-app
git init -b main && git add -A && git commit -m "✨ Generate from full-stack-blueprint"
make setup   # dependencies, database, migrations, API types
make dev     # API on :8000, visor on :5173
```

Open http://127.0.0.1:5173: the app is running. `make check` runs everything the CI runs.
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

You direct the work and a coding agent writes most of the code. Every choice follows from that:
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
| **Worktrees that run side by side** | Agents often work in several git worktrees of one project at once. They share the project's one local PostgreSQL, each worktree with its own databases, and the browser tests take a free port, so their `make setup` and `make check` runs never collide. |
| **Production the agent can check** | `obs status` reads the traces in Logfire and tells whether a commit is deployed and serving without errors, so a task ends when production confirms it. |

## What's inside

A project generated with the defaults, here called `my-app`:

```text
my-app/
├── AGENTS.md              instructions for coding agents (CLAUDE.md points here)
├── Makefile               setup · dev · check · fmt · types · migrate …
├── .agents/skills/        agent skills: change the API, ship a change, write an issue, take
│                          the next issue, and links to the skills FastAPI, Typer and Logfire
│                          ship in their packages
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

<details>
<summary><b>The full stack, piece by piece</b></summary>

- **API** (`backend/`): Python 3.14 with uv and uv_build, FastAPI, asyncpg without an ORM and a
  small packaged SQL migration runner (idempotent, PostgreSQL advisory lock, checksums),
  pydantic-settings, a Typer CLI (`migrate`, `openapi`, `obs status`), Logfire (works without a
  token), pytest against a real PostgreSQL, ruff, and pyright or ty. Optional sign-in
  (`auth: sessions`): accounts, session cookies and API keys in PostgreSQL, with pwdlib (Argon2id).
  Optional LLM agent (`agent: pydantic_ai`): Pydantic AI behind `POST /api/agent`, tested offline.
- **Visor** (`frontend/`, optional): Vite 8, React 19, TypeScript 7, Tailwind CSS 4 or plain CSS,
  a client typed from the API's OpenAPI schema (`openapi-typescript` + `openapi-fetch`), oxlint
  with type-aware rules, oxfmt (exact version), Vitest, Playwright, `@pydantic/logfire-browser` and
  Vercel Web Analytics.
- **Database** (optional): PostgreSQL 18 in docker-compose for development; Neon in production.
- **Deploy**: the API on Render (default), FastAPI Cloud, Railway or Vercel; the visor on Vercel.
  Only the chosen target's files are generated, in an EU region wherever the platform has one.
- **Repository**: a CI that skips the half a pull request does not touch and fails when the
  OpenAPI schema or the generated types are stale, workflows audited by zizmor, grouped
  Dependabot updates that only touch the lockfiles while the version ranges allow it (so they do
  not conflict with `copier update`), a 7-day wait before any new release is installed
  (Dependabot, uv, npm), VS Code settings that match the checks.

</details>

## Create your project, step by step

From an empty computer to a project that runs on your machine, lives in its own GitHub repository
and passes all its checks. The first time takes about half an hour, mostly installing tools. You
need no cloud account until you deploy.

### 1. Install the tools (once per computer)

| Tool | What it does | How to install | Needed for |
| --- | --- | --- | --- |
| **git** and **make** | Keeps your code's history; runs the project's tasks | macOS: `xcode-select --install`<br>Ubuntu/Debian: `sudo apt install git make` | every project |
| **uv** 0.9.17+ | Runs Python and installs its packages; it downloads the right Python by itself | `curl -LsSf https://astral.sh/uv/install.sh \| sh`<br>or `brew install uv` | every project |
| **Copier** 9.8+ | Generates the project from this template | `uv tool install copier` | every project |
| **Node 26 LTS** (npm 11.10+) | Runs the visor's tools | [nodejs.org](https://nodejs.org), `brew install node@26` or `nvm install 26` | the visor |
| **Docker Desktop** | Runs the local PostgreSQL; start it once after installing | [docs.docker.com/get-docker](https://docs.docker.com/get-docker/) | the database |
| **GitHub CLI** | Creates the repository from the terminal | `brew install gh` or [cli.github.com](https://cli.github.com), then `gh auth login` | optional |
| **A coding agent** | Writes code with you | [Claude Code](https://claude.com/claude-code), Codex, Cursor… | recommended |

> [!NOTE]
> **On Windows**, install [WSL 2](https://learn.microsoft.com/windows/wsl/install) with Ubuntu,
> turn on Docker Desktop's WSL 2 integration and run every command of this guide inside Ubuntu:
> the `Makefile` and the scripts need bash.

To see that everything is in place, `git --version`, `uv --version`, `copier --version`,
`node --version` and `docker info` should each print a version or a status, not an error.

### 2. Decide your answers

Every question has a default ([see them all](#options-and-defaults)). These are worth a thought:

| Question | Example | What it decides |
| --- | --- | --- |
| `project_name` | `Bus Stops` | The readable name. The short names come from it: `bus-stops` for the repository and commands, `bus_stops` for the Python package. |
| `github_repo` | `your-user/bus-stops` | The repository you create in step 4. It does not need to exist yet. |
| `with_frontend`, `with_database` | `true` | Keep both unless you want an API without a visor or without PostgreSQL. |
| `auth`, `email`, `jobs` | `none` | Sign-in (`sessions`: your own accounts; `oidc`: an identity provider), outgoing email (`smtp`) and background jobs (`postgres`). |
| `api_deploy` | `render` | Where the API runs in production. |

> [!TIP]
> **Not sure which answers fit your project?** [🧭 Choosing your options](docs/choosing-your-options.md)
> has recipes by kind of project (internal tool, SaaS, API for scripts…), a decision tree and,
> for each option, when it pays off and when to skip it.

You can change any answer later: see [Update a project](#update-a-project).

### 3. Generate the project

From the folder where you keep your projects:

```bash
copier copy gh:ebotiab/full-stack-blueprint bus-stops
```

Copier asks each question with its default: press Enter to keep it.

<details>
<summary>Without questions (what agents do)</summary>

Take the defaults and override what you need:

```bash
copier copy --defaults \
  --data project_name="Bus Stops" \
  --data github_repo=your-user/bus-stops \
  gh:ebotiab/full-stack-blueprint bus-stops
```

Or put the answers in a file:
`copier copy --defaults --data-file answers.yml gh:ebotiab/full-stack-blueprint bus-stops`.
The template has no `_tasks`, so `--trust` is never needed.

</details>

### 4. Put it in git and on GitHub

```bash
cd bus-stops
git init -b main
git add -A
git commit -m "✨ Generate from full-stack-blueprint"
gh repo create your-user/bus-stops --private --source . --push
```

<details>
<summary>Without the GitHub CLI</summary>

Create an empty repository at https://github.com/new (add no README, `.gitignore` or license: the
project brings its own files), then:

```bash
git remote add origin https://github.com/your-user/bus-stops.git
git push -u origin main
```

</details>

### 5. Install and check everything

```bash
make doctor   # checks the tools and says how to fix whatever is missing
make setup    # dependencies, PostgreSQL, migrations, API schema and types
make check    # everything the CI runs: format, lint, types, tests, build, browser tests
```

Each command ends with a summary, one line per step. The first `make check` takes a few minutes;
this is what success looks like:

```text
Summary
  ok    Python format (ruff format) (1s)
  ok    Python lint (ruff check) (0s)
  ok    Python types (pyright) (2s)
  …
  ok    Visor browser tests (Playwright) (5s)
All 12 steps passed.
```

Then save what `make setup` generated (lockfiles, API schema and types):

```bash
git add -A && git commit -m "🔧 Lock dependencies and generate API types" && git push
```

### 6. Run it

```bash
make dev
```

| What | Where |
| --- | --- |
| The visor | http://127.0.0.1:5173 |
| The API | http://127.0.0.1:8000/api (try http://127.0.0.1:8000/api/healthz) |
| Interactive API docs | http://127.0.0.1:8000/docs |

Ctrl-C stops everything.

### 7. Work with a coding agent

Open the project folder with your agent (for Claude Code, run `claude` inside it) and ask for a
change in plain words, for example:

> Add an endpoint that lists bus stops near a point, with its table and migration.

The agent reads `AGENTS.md`, which has the layout, the commands and the conventions, and the
skills in `.agents/skills/`: the project's own, for usual tasks such as changing the API, and the
ones FastAPI, Typer and Logfire ship for the installed versions. The conventions ask it to
write tests, run `make check` and open one small pull request per task, marked to merge itself as
soon as the CI passes; you can review it before then.
[Built for development with coding agents](#built-for-development-with-coding-agents) explains
why it works this way.

For work you want to hand out later, ask the agent to write it as issues instead ("write an issue
for the search by name"). Each issue it writes states its level (`light`, `standard` or
`demanding`), so you can start the session that takes it with a model to match: the project's
`AGENTS.md`, "Issues", has the table. Each issue also says when it is done, in criteria a test can
check. You approve the ones you want with a label and tell a new session to take the next one; the
project's README, "Handing work to agents", has your side of it in four steps, the one command
that prepares the repository on GitHub (`make github-setup`) and how to run the queue while you
are away.

### 8. Deploy, when you are ready

Follow the steps for your target in [Manual steps per target](#manual-steps-per-target): a few
one-time accounts and secrets, plus protecting `main` on GitHub so that pull requests merge only
when the CI passes. After that, merging into `main` deploys.

### If something fails

| Symptom | What to do |
| --- | --- |
| `make doctor` reports a problem | Run the fix it prints under the failed line, then run `make doctor` again. |
| The PostgreSQL port is taken (another project uses 5434) | Generate with another port, such as `--data postgres_port=5544`, or follow the fix `make doctor` prints. |
| After `copier update`, Docker says the name `<slug>-postgres` is already in use | The container predates the shared Compose project. `make doctor` prints the command that removes it; `make setup` then starts a new local database and migrates it. |
| Docker is installed but nothing starts | Open Docker Desktop and wait until it says it is running. |
| uv or npm cannot find a version that exists | The project only installs releases that are at least 7 days old, as a protection against compromised packages. Use a version that is a week old. |
| `make check` fails | The summary names the step. `make fmt` fixes formatting and `make types` stale API types; for anything else, the output above the summary says what broke. If you work with an agent, give it the summary. |

## Options and defaults

Which answers suit which project: [🧭 Choosing your options](docs/choosing-your-options.md).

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
| `with_database` | `true` | include PostgreSQL |
| `postgres_port` | `5434` | host port of the local PostgreSQL (asked only with a database) |
| `auth` | `none` | `none`, `sessions` (own accounts in PostgreSQL; needs the database), `oidc` (an external provider's tokens) |
| `email` | `none` | `none`, `smtp` (any provider; Mailpit locally; password reset with `sessions`; needs the database) |
| `jobs` | `none` | `none`, `postgres` (queued and periodic background jobs in PostgreSQL; needs the database) |
| `agent` | `none` | `none`, `pydantic_ai` (an LLM agent behind `POST /api/agent`, built with Pydantic AI) |
| `type_checker` | `pyright` | `pyright`, `ty` |
| `api_deploy` | `render` | `render`, `fastapi_cloud`, `railway`, `vercel` |
| `api_public_url` | the platform's usual URL | where the visor's `vercel.json` proxies `/api` (asked only with a visor and a non-Vercel API) |

<details>
<summary><b>What <code>auth: sessions</code> adds</b></summary>

Accounts with email and password, browser sessions and API keys, all in the project's PostgreSQL
and in its own code (`backend/src/<package>/auth/`, one migration, no auth service to sign up
for). It follows OWASP ASVS 5.0 and RFC 10017, which recommends a session cookie when the browser
app and the API share an origin, as they do here on every target:

- **Sessions**: an opaque token in a `__Host-` cookie (HttpOnly, Secure, SameSite=Lax), stored as
  a SHA-256 hash; 7 days without use or 30 in total end it; logout deletes it, and a new password
  or a deactivated account ends every session of the user. No secret key to generate or rotate.
- **Passwords**: Argon2id through pwdlib with OWASP's minimum profile, rehashed at login when the
  parameters change; the same answer and the same work for an unknown email and a wrong password;
  ten attempts per account, then one per minute (a token bucket in PostgreSQL, so it also works on
  serverless functions).
- **Cross-site requests**: a request that changes state with the cookie must carry
  `Sec-Fetch-Site: same-origin` (or a listed `Origin` in browsers from before 2023).
- **API keys** for scripts and projects without a visor: `Authorization: Bearer <key>`, created,
  listed and revoked with the CLI, which also creates the accounts (there is no sign-up route).
- **Routes** take `user: CurrentUser` or `AdminUser` (the example `/api/messages` does);
  `tests/test_auth.py` checks every rule above against the real PostgreSQL.
- **Visor**: a sign-in form until `/api/auth/me` answers with a user, and a sign-out button; the
  visor never handles a token. Playwright tests cover the form.

`none` stays the default: a project without accounts carries no security code, and
`copier update --defaults --data auth=sessions` adds it later.

</details>

<details>
<summary><b>What <code>auth: oidc</code> adds</b></summary>

For projects that need what an identity provider sells (SSO and SAML, organizations, MFA with
recovery, passkeys, a ready account UI): the provider owns the accounts and the API verifies its
signed tokens, sent as `Authorization: Bearer`. One verifier fits Auth0, Keycloak, Zitadel, Logto,
Kinde, Pocket ID, Supabase and Neon Auth (and Clerk, through `azp`):

- **Keys** come from the provider's JWKS (found through OpenID discovery unless set), fetched with
  the project's async httpx, cached for an hour and fetched again on an unknown key id at most
  once a minute.
- **Checks**: signature with asymmetric algorithms only (RS256, ES256, EdDSA, which rules out
  HS256 confusion), issuer, expiry with 30 seconds of leeway and the API's audience. A dedicated
  issuer can use tokens without `aud` by configuring allowed `azp` values (frontend origins for
  Clerk). When both restrictions are set, both must pass. Settings are `<PREFIX>AUTH_ISSUER`, `AUTH_AUDIENCE`, `AUTH_JWKS_URL`,
  `AUTH_ALGORITHMS`, `AUTH_AUTHORIZED_PARTIES` and `AUTH_EMAIL_CLAIM`.
- **Users**: with a database, one row per `(issuer, subject)`, created on first sight; without
  one, `CurrentUser` comes from the claims alone. It works with or without the database.
- **Visor**: sign-in at the provider with the code flow and PKCE (`oidc-client-ts`,
  `react-oidc-context`) and an `openapi-fetch` middleware that sends the access token; the example
  `/api/messages` requires it. The tokens live in `sessionStorage`, readable by any script on the
  page, which is why `sessions` is the first choice for apps with personal data.
- **Tests** run offline: a test key signs the tokens and a fake provider serves its keys; Playwright
  answers the provider's requests itself.

</details>

<details>
<summary><b>What <code>email: smtp</code> adds</b></summary>

Outgoing email through SMTP, which every transactional provider offers (Resend, Postmark, Amazon
SES, Brevo…), so no provider SDK and no lock-in:

- **Sending**: `backend/src/<package>/mail.py` builds plain-text messages and sends them with the
  standard library's `smtplib` in a thread; routes hand them to a background task, so the response
  never waits for the mail server. `send-test-email` checks the production settings.
- **Locally**: Mailpit in `docker-compose.yml` (started with PostgreSQL) catches every message and
  shows it at http://localhost:8025. Nothing needs credentials or leaves the machine.
- **With `auth=sessions`**: password reset. `POST /api/auth/password-reset` emails a one-time code
  (8 characters, stored as a hash, valid for an hour, three emails per account then one every ten
  minutes) and answers the same whether or not the account exists; `/confirm` sets the new password
  and ends every session. Each guess spends the account's password attempts.
- **Visor** (with `auth=sessions`): "Forgot your password?" on the sign-in form asks for the
  code, then the new password; Playwright tests cover both steps.
- **Tests** replace the mailer (no SMTP server needed) and `smtplib` itself.

</details>

<details>
<summary><b>What <code>jobs: postgres</code> adds</b></summary>

Background work kept in the project's PostgreSQL, with no queue service (no Redis), in about 200
lines of plain SQL under `backend/src/<package>/jobs/`:

- **Queued jobs**: `queue.enqueue(conn, "task", {...})` inside the route's transaction (if the
  change rolls back, the job is never queued), then `run_soon` starts it right after the response.
  Workers claim jobs with `FOR UPDATE SKIP LOCKED` and a 5-minute lease (a dead worker's job runs
  again); failures retry five times with doubling delays, then stay for `jobs failed` / `jobs retry`.
- **Periodic tasks**: `Every(minutes=…)` or `Daily(at=…)` (UTC), queued once per period however
  many instances or ticks there are.
- **Who runs them**: the API process itself (`JOBS_IN_PROCESS`), `jobs work` as a dedicated
  worker, and `/api/jobs/tick` (with `CRON_SECRET`) for a scheduler. Railway keeps the API running,
  so the API does it all; on Render, FastAPI Cloud and Vercel, which put an idle API to sleep or
  run it as functions, `.github/workflows/jobs-tick.yml` calls the tick every 10 minutes for free.
- **Tests** against the real PostgreSQL: retries, leases, concurrent workers, one run per period,
  the tick and the CLI.

Delivery is at least once, so tasks must be safe to repeat. Long jobs (beyond a few minutes) want a
dedicated worker, which costs money on every target.

</details>

<details>
<summary><b>What <code>agent: pydantic_ai</code> adds</b></summary>

The basics of an app that uses an LLM agent, in place from the first commit, under
`backend/src/<package>/agent/`, with [Pydantic AI](https://ai.pydantic.dev) (`pydantic-ai-slim`
with the Anthropic and OpenAI providers, light enough for serverless functions):

- **One agent** (`assistant.py`): instructions, an example tool (the current UTC time), a typed
  output and limits on every run: 8,000 tokens per model response, 5 model requests and 40,000
  tokens in all, 2 minutes. It is built without a model, so the API starts without any key.
- **The model** from `<PREFIX>AI_MODEL` (default `anthropic:claude-opus-5-5`; `anthropic:…`,
  `openai:…` or `gateway/…` for the Pydantic AI Gateway; other providers need their extra, such
  as `pydantic-ai-slim[groq]`) and the provider's own key variable (`ANTHROPIC_API_KEY`…), also
  read from `backend/.env` locally.
- **`POST /api/agent`**: a question in, the typed answer out; 503 until a key is set, 422 past the
  limits, 504 past the time, 502 when the provider fails (without echoing its message). With
  `auth` it needs a signed-in user; without, it is public, so set a spending limit at the provider.
- **Logfire** traces each run, model request and tool call, with the text of questions and answers
  unless `<PREFIX>AGENT_TRACE_CONTENT=false`.
- **Tests** never call a real model (`tests/conftest.py` blocks it): Pydantic AI's `TestModel` and
  `FunctionModel` cover the tool, the limits, a failing provider and the missing key.
- **Skills**: `building-pydantic-ai-agents`, `logfire-evals` and `logfire-gateway`, linked from the
  installed packages like the others.

No chat screen in the visor and no conversation history yet: the visor can call the route through
its typed client like any other, and history is a table away when the project needs it.

</details>

<details>
<summary><b>What <code>docs: zensical</code> adds</b></summary>

A documentation site for the people who use the project, next to the README, built by
[Zensical](https://zensical.org): the static site generator from the team behind Material for
MkDocs, which is now in maintenance mode, and the one FastAPI's own documentation uses.

- **Pages** in `docs/` as Markdown, with a skeleton to fill in: home, getting started,
  architecture (with a diagram of the project's parts), API and deployment. `zensical.toml` has
  the title, the menu and the theme (light and dark, search, an "edit this page" link).
- **Commands**: `make docs` serves the site with live reload; `make docs-build` builds it and
  fails on warnings such as a broken link. It is a step of `make check`, so the CI builds the
  site on every pull request that touches it.
- **Publishing**: `.github/workflows/docs.yml` deploys to GitHub Pages on every push to `main`
  that changes the site. Turning Pages on is one manual step; until then the workflow builds and
  skips the deploy.
- **Dependencies**: `zensical` in the backend's `dev` group, so it is locked in `uv.lock`, waits
  7 days like every other release and never reaches the production image.

`markdown` stays the default: a README is enough for most projects, and
`copier update --defaults --data docs=zensical` adds the site later.

</details>

<details>
<summary><b>What each deploy target generates</b></summary>

| `api_deploy` | Files | Migrations run | Deployed commit read from |
| --- | --- | --- | --- |
| `render` | `backend/Dockerfile`, `render.yaml` | at API start-up (free plan has no pre-deploy) | `RENDER_GIT_COMMIT` |
| `fastapi_cloud` | `[tool.fastapi] entrypoint`, `.github/workflows/deploy-api.yml` | at API start-up | `backend/DEPLOYED_COMMIT`, written by the workflow |
| `railway` | `backend/Dockerfile`, `.railway/railway.ts` | Railway pre-deploy command | `RAILWAY_GIT_COMMIT_SHA` |
| `vercel` | root `vercel.json` (services), `.github/workflows/deploy.yml` with a database | in the deploy workflow, before deploying | `VERCEL_GIT_COMMIT_SHA` |

Every project also reads its own `<PREFIX>COMMIT` first. With a visor, `frontend/vercel.json`
deploys it to Vercel; with `vercel`, visor and API share one project and one domain (`/api`), so
there is no CORS anywhere. API responses carry `Cache-Control: no-store` unless a route sets its
own, and `frontend/vercel.json` sends `x-vercel-enable-rewrite-caching: 0` for `/api`: Vercel
projects created since 2026-04-06 otherwise let its CDN cache what a proxied API returns. Its
`routes` rule also adds `x-origin-secret`, from the Vercel variable `ORIGIN_SECRET`, to every
proxied request: with the same value in `<PREFIX>ORIGIN_SECRET`, the API refuses /api requests that
skip Vercel. Both are optional and go together. Railway
uses `.railway/railway.ts` (Infrastructure as Code) because its `railway.json`/`railway.toml`
format is deprecated and stops being read on 2026-12-01.

</details>

<details>
<summary><b>Defaults and versions that will change</b></summary>

Two defaults, each a one-line edit in `copier.yml` (the comment above the question says which line):

- **`type_checker: ty`** once ty publishes a stable 1.0 release. Until then it is a 0.0.x beta:
  faster than pyright, but its diagnostics still change between releases. Projects on pyright
  meanwhile run ty in an informational CI job ("ty preview") that never fails and lists what ty
  finds in its summary.
- **`api_deploy: fastapi_cloud`** once FastAPI Cloud offers all of: an EU region, a Dockerfile or a
  command that runs before start-up (for migrations), rollbacks that are no longer "coming soon",
  and active usage-based billing. Until then Render is the default: Docker, Frankfurt, a free plan.

Two versions held back until every part of a project can run them:

- **Python 3.15** (released in October 2026) once every deploy target runs it: Vercel's Python
  runtime listed 3.12 to 3.14 in November 2026, and FastAPI Cloud needs the same check. The version
  is written in `backend/pyproject.toml` (`requires-python`, ruff's `target-version` and the type
  checker's version), `backend/.python-version`, the workflows, the Dockerfile's base image,
  the standard-library list in `copier.yml` and the paths of the library-skill links in
  `template/.agents/skills/` (`python3.14`).
- **PostgreSQL 19** (released on 19 November 2026) once it has its first minor release and Neon
  offers it for new projects. The version is written in `docker-compose.yml` (the image and the
  volume's name) and in the CI's `postgres` service.

One tool to replace:

- **openapi-typescript**, which generates the visor's `schema.d.ts`, has been in maintenance mode
  since 19 September 2026 (no updates, no security fixes). It stays pinned at 7.13.0, run with
  `npx` in its own TypeScript 5. Its successor is **openapi-typesafe**, a fork that presents
  itself as a drop-in replacement ready for TypeScript 7. From its 1.0 release (1.0.0-rc.16 on
  18 November 2026), switch the two `npx` commands in `frontend/package.json` (`types`,
  `types:print`) and run `make types`. For this template's schema its output is already the same
  except for the header comment. The same fork aims to replace `openapi-fetch`, so check that too
  then. `make schema-check` catches any difference in the generated types.

</details>

## Manual steps per target

Generating and checking a project needs no account, and nothing in the template creates cloud
resources. Deploying needs these one-time steps; the generated project's README ("Deploy") repeats
the ones that apply, with its own names filled in.

For every project:

- **Logfire**: create a project; a write token as `LOGFIRE_TOKEN` on the API's platform; a read
  token in `~/.config/<slug>/logfire-read-token` for `obs status`; for browser errors, a frontend
  application's token and regional URL as `VITE_LOGFIRE_TOKEN` and `VITE_LOGFIRE_BASE_URL` in Vercel.
- **Neon** (with a database): a project in an EU region (`aws-eu-central-1`); the direct connection
  string for Render, Railway, FastAPI Cloud and migrations; the pooled one (`-pooler`) for Vercel.
- **GitHub**: protect `main` with the required checks `Backend` and `Frontend`, and allow auto-merge.
- **Email** (with `email: smtp`): an SMTP provider with your sending domain verified, and its
  `SMTP_*` settings plus `EMAIL_FROM` (with the project's prefix) on the API's platform.
- **Agent** (with `agent: pydantic_ai`): the model provider's key on the API's platform,
  `ANTHROPIC_API_KEY` for the default model or the variable of the provider in `<PREFIX>AI_MODEL`
  (`OPENAI_API_KEY`, `PYDANTIC_AI_GATEWAY_API_KEY`), and a spending limit at the provider.
- **Documentation site** (with `docs: zensical`): in the repository's Settings → Pages, choose
  "GitHub Actions" as the source. GitHub Pages is public; a private repository needs a paid plan.
- **Background jobs** (with `jobs: postgres`, except on Railway): a `CRON_SECRET` on the API's
  platform and in GitHub, and the repository variable `API_URL`, for `jobs-tick.yml`.

Then the steps for your target:

<details>
<summary><b>Render</b> (default)</summary>

New → Blueprint → the repository; set `DATABASE_URL` and `LOGFIRE_TOKEN` when asked.

</details>

<details>
<summary><b>FastAPI Cloud</b></summary>

`fastapi login`, a first `fastapi deploy` from `backend/`, `fastapi cloud setup-ci --secrets-only`
(GitHub secrets `FASTAPI_CLOUD_TOKEN`, `FASTAPI_CLOUD_APP_ID`), and `fastapi cloud env set` for
`DATABASE_URL`, `LOGFIRE_TOKEN` and `<PREFIX>ENVIRONMENT`.

</details>

<details>
<summary><b>Railway</b></summary>

`npm install --prefix .railway`, `railway link`, `railway config apply`; then `DATABASE_URL`,
`LOGFIRE_TOKEN`, a public domain and "Wait for CI" in the dashboard.

</details>

<details>
<summary><b>Vercel</b> (the visor, or the <code>vercel</code> target)</summary>

Import the repository: root `frontend` for the visor alone, the repository root for the `vercel`
target. Set the environment variables `LOGFIRE_TOKEN`, `VITE_LOGFIRE_TOKEN`, `VITE_LOGFIRE_BASE_URL` and, for `vercel` with
a database, `DATABASE_URL` (pooled), plus the GitHub secrets of `deploy.yml` (`DATABASE_URL`
direct, `VERCEL_TOKEN`, `VERCEL_ORG_ID`, `VERCEL_PROJECT_ID`). With a non-Vercel API, check the
API URL in `frontend/vercel.json`.

</details>

## Commit style

Generated projects default to `commit_style=gitmoji`: one Unicode emoji, a space and a concise
English imperative summary, without a trailing period. For example, `🐛 Reject expired sessions`.
The generated `AGENTS.md` defines eight categories: features (✨), fixes (🐛), docs (📝),
refactoring (♻️), tests (✅), CI (👷), dependency upgrades (⬆️) and configuration/maintenance (🔧).
Choose the main purpose of a change and keep its summary understandable without the emoji.
`plain` uses the same descriptive English summary without emojis or shortcodes, for example
`Fix expired session handling`.

Agents apply the saved style to individual commits and PR titles. `ship-a-change` normalizes
the final PR title, passes it explicitly as the squash subject, and checks the commit on `main`.
Bot commits need not be rewritten; their PR title and final squash subject follow the project.
There are no hooks or new dependencies. This small Gitmoji-based convention is not Conventional
Commits and adds no version or changelog automation. It provides a visual cue for reviewing agent
work; `plain` suits teams that prefer text, screen readers or tooling that handles emoji poorly.
See the [research and tradeoffs](docs/commit-style.md), including FastAPI's documented PR-title
policy and observed squash history.

To generate without emojis:

```bash
copier copy --defaults --data commit_style=plain gh:ebotiab/full-stack-blueprint my-project
```

To change an existing project, from a clean worktree:

```bash
copier update --defaults --data commit_style=plain
```

Use `--data commit_style=gitmoji` to opt back in. Commit `.copier-answers.yml` and the rendered
instructions together; later `copier update --defaults` keeps the saved answer. A project made
before this option has no answer and takes `gitmoji` on its first update. Pass
`--data commit_style=plain` on that update to preserve its previous plain style. Resolve any
instruction conflicts with the project's own rules. Historical commits are never rewritten.

## Update a project

Copier remembers the answers in the project's `.copier-answers.yml`. When the template improves,
read the [release notes](https://github.com/ebotiab/full-stack-blueprint/releases) from your
project's version (`_commit` in that file) to the latest: they say what changes, including any new
default the project would take and the `--data` that keeps the old behavior. Then:

```bash
cd my-project
git status                                # must be clean
copier update --defaults                  # latest tagged release of the template
copier update --defaults --vcs-ref=HEAD   # or the template's latest commit
make setup && make check
```

Copier merges the template's changes with yours; conflicts appear as inline markers. Changing an
answer is also an update: `copier update --defaults --data api_deploy=railway`.
For commit messages, a missing answer takes the new `gitmoji` default; use
`--data commit_style=plain` to retain plain messages (see [Commit style](#commit-style)).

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
```

The CI (`.github/workflows/ci.yml`) runs five combinations that cover every value of every option,
including default Gitmoji and plain messages in the Vercel/no-database row and the documentation
site in the Railway and API-only rows, plus the name-length
and update checks (including commit-style persistence and the GitHub set-up), on every pull request and every Monday: a new
release of a dependency can break new projects without any commit here.
Agents working on the template read [AGENTS.md](AGENTS.md).

A release is an annotated tag (`vX.Y.Z`) on `main`, and pushing it runs two workflows.
`.github/workflows/release.yml` publishes the GitHub Release: its notes open with the tag's message
and list the pull requests merged since the previous version. `.github/workflows/update-example.yml`
runs `scripts/update-example.sh` on a checkout of the example project and opens a pull request
there, which merges itself when the example's CI passes. The script also passes the example's
non-default answers (`auth=sessions`, `agent=pydantic_ai`). It needs the secret `EXAMPLE_REPO_TOKEN` (the workflow's
first comment says which token).
The update workflow reads the example's saved `commit_style` for its commit, PR title and explicit
squash subject; a saved `plain` answer is respected.

## License

[MIT](LICENSE). It covers the template itself; projects generated from it are yours to license as
you wish.
