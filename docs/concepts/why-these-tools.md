# Why these tools

A generated project uses about twenty tools. This page says, for each one, what it is in a
sentence and why it is here. You do not need to know them to start: the `Makefile` runs them for
you, and the agent knows how to use them.

Two ideas explain most of the choices:

- **Explicit over clever.** A coding agent writes most of the code, so tools that show what
  happens are preferred to tools that save typing by hiding it.
- **Fast and strict.** Checks run on every change, so they must be quick, and they must give a
  clear verdict.

## The API

**[Python 3.14](https://www.python.org)**
:   The language of the API. It is widely known, readable and has a library for almost
    everything, which also means agents write it well.

**[uv](https://docs.astral.sh/uv/)**
:   Installs Python itself and the project's packages, and runs its commands. It replaces several
    older tools (pip, virtualenv, pyenv) with one that is much faster. It also writes a
    *lockfile* (`uv.lock`): the exact version of every package, so every machine and the CI
    install the same.

**[FastAPI](https://fastapi.tiangolo.com)**
:   The framework that turns Python functions into an API. You declare with types what a route
    takes and returns; FastAPI validates the requests and writes the API's documentation and its
    OpenAPI schema from those same types. That schema is what lets the visor be checked against
    the API ([Contracts that machines check](contracts.md)).

**[asyncpg](https://magicstack.github.io/asyncpg/), with plain SQL and no ORM**
:   asyncpg is the library that talks to PostgreSQL. Queries are written in SQL, the database's
    own language. Many projects use an ORM instead, a library that writes the SQL from Python
    objects. An ORM saves people from writing SQL; for an agent that work is cheap, while an ORM
    adds a second language to learn and queries generated out of sight. With plain SQL, what the
    database is asked is exactly what the file says.

**SQL migrations**
:   A *migration* is a change to the database's structure, such as a new table. Here each is a
    numbered `.sql` file, applied in order by a small runner that is part of the project. No
    migration tool to learn: the file is the change.

**[pydantic-settings](https://docs.pydantic.dev/latest/concepts/pydantic_settings/)**
:   Reads the project's configuration from environment variables and checks their types. Every
    setting has a default that works on your machine.

**[Typer](https://typer.tiangolo.com)**
:   Builds the project's command-line tool (`migrate`, `openapi`, `obs status`) from Python
    functions, in the same style as FastAPI.

## The database

**[PostgreSQL 18](https://www.postgresql.org)**
:   The database. It is free, reliable and does much more than store rows: here it also holds the
    sessions, the background jobs and the rate limits, so the project needs no other service.

**[Docker](https://www.docker.com)**
:   Runs programs in isolated *containers*. Here it runs PostgreSQL on your machine, the same
    version as production, without installing it on your system.

**[Neon](https://neon.com)**
:   A hosted PostgreSQL for production, with a free plan and regions in the EU.

## The visor

**[React 19](https://react.dev) and [TypeScript 7](https://www.typescriptlang.org)**
:   React is the most used library for building browser interfaces out of components. TypeScript
    is JavaScript with types, which is what lets the visor's calls to the API be checked.

**[Vite 8](https://vite.dev)**
:   Serves the visor while you develop, reloading in the browser as you save, and builds the
    files for production.

**[Tailwind CSS 4](https://tailwindcss.com)** *(or plain CSS)*
:   Styles components with small classes written next to the markup. The alternative,
    `ui: css`, is one small stylesheet with nothing to learn or install.

**[openapi-typescript](https://openapi-ts.dev) and openapi-fetch**
:   Generate the visor's types from the API's schema and make calls that are checked against
    them. If the API changes and the visor does not follow, it stops compiling.

## The checks

**[ruff](https://docs.astral.sh/ruff/)**
:   Formats Python code and finds common mistakes, in a fraction of a second. A *formatter*
    settles how code looks so nobody argues about it; a *linter* points at likely bugs.

**[pyright](https://microsoft.github.io/pyright/) or [ty](https://docs.astral.sh/ty/)**
:   The Python type checker. pyright is the default because it is stable and is the engine behind
    VS Code's Python support. ty is faster and will become the default at its 1.0.

**[pytest](https://docs.pytest.org)**
:   Runs the API's tests, against a real PostgreSQL.

**[oxlint and oxfmt](https://oxc.rs)**
:   The linter and the formatter of the visor, both very fast.

**[Vitest](https://vitest.dev) and [Playwright](https://playwright.dev)**
:   Vitest runs the visor's unit tests. Playwright drives a real browser to test the visor as a
    person would use it.

**[zizmor](https://docs.zizmor.sh)**
:   Audits the GitHub Actions workflows for security problems.

## The repository

**[GNU Make](https://www.gnu.org/software/make/)**
:   An old, universal tool that gives each task one short name: `make setup`, `make check`. People
    and agents run the same commands, on every machine.

**[GitHub Actions](https://docs.github.com/actions)**
:   Runs the checks on every pull request (the CI) and some deploys.

**[Dependabot](https://docs.github.com/code-security/dependabot)**
:   Opens a pull request every week with the updates of the project's dependencies.

**[Copier](https://copier.readthedocs.io)**
:   Generates the project from this template and, unlike most generators, can later
    [update it](../guide/update.md) when the template improves.

## Production

**[Logfire](https://pydantic.dev/logfire)**
:   Records what the deployed project does: each request, each query and each error, as *traces*.
    It is how you, and the agent, see whether a deploy works: the project declares Logfire's MCP
    server, so the agent queries the traces itself ("is the commit I merged live and without
    errors?", "what is failing?"). It sends nothing without a token, so local development needs
    no account.

**[Render](https://render.com), [FastAPI Cloud](https://fastapicloud.com), [Railway](https://railway.com) or [Vercel](https://vercel.com)**
:   Where the API runs. Render is the default: it runs a Docker image in Frankfurt and has a free
    plan. [Choosing your options](../choosing-your-options.md) compares them. The visor runs on
    Vercel.

## Optional parts

**[Pydantic AI](https://ai.pydantic.dev)** (`agent: pydantic_ai`)
:   A library for building an LLM agent *inside* your app, with typed outputs and tests that never
    call a real model. This is an agent your users talk to, not the coding agent that writes your
    project.

**[Zensical](https://zensical.org)** (`docs: zensical`)
:   Builds a documentation site from Markdown files. It comes from the team behind Material for
    MkDocs and is the tool FastAPI's own documentation uses. This site is built with it.

## Protections that apply to all of them

- **A 7-day wait.** uv, npm and Dependabot only install releases that are at least a week old: a
  compromised release is usually found and withdrawn within days.
- **Lockfiles.** Exact versions are recorded and committed, so an install today and one next
  month give the same result.
- **Pinned actions.** GitHub Actions are referenced by an exact commit, which cannot be moved to
  other code as a version tag can.
