# Quick start

For a computer that already has the tools. First time? Follow
[Create your project, step by step](step-by-step.md) instead: it starts from an empty computer.

## Before you start

You need [uv](https://docs.astral.sh/uv/), [Node 26](https://nodejs.org) and
[Docker Desktop](https://docs.docker.com/get-docker/), running.

For a Python-only API, add `--data with_frontend=false` to `copier copy`. You can skip Node.
For a stateless API, also use `--data with_database=false` to skip Docker. The local API docs
are at <http://localhost:8000/docs>. Leave `agent=none` unless the product calls a model.

## Six commands

```bash
uv tool install copier                              # once per computer
copier copy gh:ebotiab/full-stack-blueprint my-app  # Enter keeps each default
cd my-app
git init -b main && git add -A && git commit -m "✨ Generate from full-stack-blueprint"
make setup   # dependencies, database, migrations, API types
make dev     # API on :8000, visor on :5173
```

Open <http://localhost:5173>. The app is running:

<figure markdown>
  ![The visor of a new project: the project's name and one message from the database](../assets/visor-light.png#only-light){ .screenshot width="640" }
  ![The visor of a new project: the project's name and one message from the database](../assets/visor-dark.png#only-dark){ .screenshot width="640" }
  <figcaption>One page, one message, read from PostgreSQL through the API.</figcaption>
</figure>

++ctrl+c++ stops it. To run everything the CI runs:

```bash
make check
```

!!! note "About the emoji in the commit message"

    Generated projects start commit messages with an emoji by default (`commit_style=gitmoji`).
    To leave emojis out, add `--data commit_style=plain` when you generate, and drop the emoji
    from the examples in these pages. [Commit style](../commit-style.md) has the details.

## What just happened

| Command | What it did |
| --- | --- |
| `copier copy …` | Asked the template's questions and wrote the project into `my-app/`. |
| `git init …` | Put the project under version control. Copier needs this later to update it. |
| `make setup` | Installed the dependencies, started PostgreSQL in Docker, created the tables and generated the API's schema and the visor's types. |
| `make dev` | Started the API and the visor. Both reload when you save a file. |

## Where things are

| What | Where |
| --- | --- |
| The visor | <http://localhost:5173> |
| The API | <http://localhost:8000/api>, for example <http://localhost:8000/api/healthz> |
| The API's interactive docs | <http://localhost:8000/docs> |
| The code | `backend/` for the API, `frontend/` for the visor. [What's inside](../reference/whats-inside.md) has the map. |

## Next

- [Work with a coding agent](work-with-an-agent.md): ask for your first change.
- [Choosing your options](../choosing-your-options.md): sign-in, email, background jobs, an LLM
  agent, where the API runs.
- [Deploy](deploy.md), when you are ready.
- [If something fails](troubleshooting.md), when a command did not end well.
