# Why these tools

A generated project uses about twenty tools. This page says what each one is, in a sentence, and
why it is here.

You do not need to know them to start. The `Makefile` runs them for you, and the agent knows how
to use them.

Two ideas explain most of the choices:

- **Explicit over clever.** The agent writes the code, so a tool that shows what happens beats a
  tool that saves typing by hiding it.
- **Fast and strict.** Checks run on every change. They must be quick, and they must give a
  clear verdict.

## The stack at a glance

| Part | Tools |
| --- | --- |
| [The API](#the-api) | Python 3.15, uv, FastAPI, asyncpg with plain SQL, SQL migrations, pydantic-settings, Typer |
| [The database](#the-database) | PostgreSQL 18, Docker on your computer, Neon in production |
| [The visor](#the-visor) | React 19, TypeScript 7, Vite 8, Tailwind CSS 4, openapi-typescript and openapi-fetch |
| [The checks](#the-checks) | ruff, pyright or ty, pytest, oxlint and oxfmt, Vitest, Playwright, zizmor |
| [The repository](#the-repository) | GNU Make, GitHub Actions, Dependabot, Copier |
| [Production](#production) | Logfire, and Render, FastAPI Cloud, Railway or Vercel |
| [Optional parts](#optional-parts) | Pydantic AI, Zensical |

## The API

**[Python 3.15](https://www.python.org)**
:   The language of the API. It is widely known and readable, and it has a library for almost
    everything. Agents write it well.

**[uv](https://docs.astral.sh/uv/)**
:   Installs Python itself and the project's packages, and runs its commands. One fast tool
    replaces several older ones (pip, virtualenv, pyenv). It also writes a *lockfile*
    (`uv.lock`): the exact version of every package, so that every computer and the CI install
    the same.

**[FastAPI](https://fastapi.tiangolo.com)**
:   The framework that turns Python functions into an API. You declare with types what a route
    takes and returns. From those types, FastAPI validates the requests and writes the API's
    documentation and its OpenAPI schema. That schema is what lets the visor be checked against
    the API ([Contracts that machines check](contracts.md)).

**[asyncpg](https://magicstack.github.io/asyncpg/), with plain SQL and no ORM**
:   asyncpg is the library that talks to PostgreSQL. Queries are written in SQL, the database's
    own language. Many projects use an ORM instead: a library that writes the SQL from Python
    objects. An ORM saves people from writing SQL. For an agent that work is cheap, and an ORM
    adds a second language and queries generated out of sight. With plain SQL, what the database
    is asked is exactly what the file says. While PostgreSQL runs the query, asyncpg lets the
    API answer other requests. See [Why the project uses async](why-async.md).

**SQL migrations**
:   A *migration* is a change to the database's structure, such as a new table. Here each one is
    a numbered `.sql` file. A small runner, part of the project, applies them in order. There is
    no migration tool to learn: the file is the change.

**[pydantic-settings](https://docs.pydantic.dev/latest/concepts/pydantic_settings/)**
:   Reads the project's configuration from environment variables and checks their types. Every
    setting has a default that works on your computer.

**[Typer](https://typer.tiangolo.com)**
:   Builds the project's command-line tool (`migrate`, `openapi`, `obs status`) from Python
    functions, in the same style as FastAPI.

## The database

**[PostgreSQL 18](https://www.postgresql.org)**
:   The database. It is free and reliable, and it does much more than store rows. Here it also
    holds the sessions, the background jobs and the rate limits, so the project needs no other
    service.

**[Docker](https://www.docker.com)**
:   Runs programs in isolated *containers*. Here it runs PostgreSQL 18 on your computer, without
    installing it on your system.

**[Neon](https://neon.com)**
:   The default hosted PostgreSQL example, with schema-only branches for testing. Supabase
    also works as a PostgreSQL host. [Compare providers and safeguards](../reference/engineering-review.md#neon-or-supabase).

## The visor

**[React 19](https://react.dev) and [TypeScript 7](https://www.typescriptlang.org)**
:   React is the most used library for building browser interfaces out of components. TypeScript
    is JavaScript with types. The types are what let the visor's calls to the API be checked.

**[Vite 8](https://vite.dev)**
:   Serves the visor while you develop and reloads the browser as you save. It also builds the
    files for production.

**[Tailwind CSS 4](https://tailwindcss.com)** *(or plain CSS)*
:   Styles components with small classes written next to the markup. The alternative,
    `ui: css`, is one small stylesheet with nothing to learn or install.

**[React Router](https://reactrouter.com) and [TanStack Query](https://tanstack.com/query)** *(with `visor: app`)*
:   React Router gives each screen its own address, so a link or a reload lands on the same
    screen. TanStack Query keeps what the API answered: screens that show the same data share one
    request, and the data refreshes after a change. A visor that stays on one page needs neither,
    so the default leaves them out.

**[openapi-typescript](https://openapi-ts.dev) and openapi-fetch**
:   openapi-typescript generates the visor's types from the API's schema. openapi-fetch makes
    calls that are checked against them. If the API changes and the visor does not follow, the
    visor stops compiling.

## The checks

**[ruff](https://docs.astral.sh/ruff/)**
:   Formats Python code and finds common mistakes, in a fraction of a second. A *formatter*
    settles how code looks, so nobody argues about it. A *linter* points at likely bugs.

**[pyright](https://microsoft.github.io/pyright/) or [ty](https://docs.astral.sh/ty/)**
:   ty powers Python navigation, completions and diagnostics in VS Code. New projects require ty
    in CI. Projects configured with `type_checker=pyright` require Pyright and get ty findings as
    pull request annotations. Both profiles use the ty installed in `backend/.venv`.

**[pytest](https://docs.pytest.org)**
:   Runs the API's tests, against a real PostgreSQL.

**[oxlint and oxfmt](https://oxc.rs)**
:   The linter and the formatter of the visor, both very fast.

**[Vitest](https://vitest.dev) and [Playwright](https://playwright.dev)**
:   Vitest runs the visor's unit tests. Playwright drives a real browser and tests the visor as
    a person would use it.

**[zizmor](https://docs.zizmor.sh)**
:   Audits the GitHub Actions workflows for security problems.

## The repository

**[GNU Make](https://www.gnu.org/software/make/)**
:   An old, universal tool that gives each task one short name: `make setup`, `make check`.
    People and agents run the same commands, on every computer.

**[GitHub Actions](https://docs.github.com/actions)**
:   Runs the checks on every pull request (the CI) and some deploys.

**[Dependabot](https://docs.github.com/code-security/dependabot)**
:   Opens a pull request every week with the updates of the project's dependencies.

**[Copier](https://copier.readthedocs.io)**
:   Generates the project from this template. Unlike most generators, it can later
    [update the project](../guide/update.md) when the template improves.

## Production

**[Logfire](https://pydantic.dev/logfire)**
:   Records what the deployed project does, as *traces*: each request, each query and each
    error. It is how you and the agent see whether a deploy works. The project declares
    Logfire's MCP server, so the agent asks the traces itself: "is the commit I merged live and
    without errors?", "what is failing?". Logfire sends nothing without a token, so you need no
    account to develop.

**[Render](https://render.com), [FastAPI Cloud](https://fastapicloud.com), [Railway](https://railway.com) or [Vercel](https://vercel.com)**
:   Where the API runs. Render is the default: it runs a Docker image in Frankfurt and has a
    free plan. [Choosing your options](../choosing-your-options.md) compares the four. The visor
    runs on Vercel.

## Optional parts

**[Pydantic AI](https://ai.pydantic.dev)** (`agent: pydantic_ai`)
:   A library for building an LLM agent *inside* your app, with typed outputs and tests that
    never call a real model. This is an agent your users talk to. It is not the coding agent
    that writes your project.

**[Zensical](https://zensical.org)** (`docs: zensical`)
:   Builds a documentation site from Markdown files. It comes from the team behind Material for
    MkDocs, and FastAPI's own documentation uses it. This site is built with it.

## Protections that apply to all of them

| Protection | What it does | Why |
| --- | --- | --- |
| **A 7-day wait** | uv, npm and Dependabot only install releases that are at least a week old. | A compromised release is usually found and withdrawn within days. |
| **Lockfiles** | Exact versions are recorded and committed. | An install today and one next month give the same result. |
| **Pinned actions** | GitHub Actions are referenced by an exact commit. | A version tag can be moved to other code. A commit cannot. |
