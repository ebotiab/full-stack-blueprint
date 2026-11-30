# Quick start

For a computer that already has the tools. If this is your first time, follow
[Create your project, step by step](step-by-step.md) instead: it starts from an empty computer.

## Before you start

You need [uv](https://docs.astral.sh/uv/), [Node 26](https://nodejs.org) and
[Docker Desktop](https://docs.docker.com/get-docker/) running.

## Six commands

```bash
uv tool install copier                              # once per computer
copier copy gh:ebotiab/full-stack-blueprint my-app  # Enter keeps each default
cd my-app
git init -b main && git add -A && git commit -m "✨ Generate from full-stack-blueprint"
make setup   # dependencies, database, migrations, API types
make dev     # API on :8000, visor on :5173
```

Open <http://127.0.0.1:5173>: the app is running. `make check` runs everything the CI runs.

!!! note "About the emoji in the commit message"

    Generated projects start commit messages with an emoji by default (`commit_style=gitmoji`).
    Add `--data commit_style=plain` when generating to leave emojis out, and leave it out of
    the examples in these pages too. [Commit style](../commit-style.md) has the details.

## What just happened

| Command | What it did |
| --- | --- |
| `copier copy …` | Asked the template's questions and wrote the project into `my-app/`. |
| `git init …` | Put the project under version control. Copier needs this later to update it. |
| `make setup` | Installed the dependencies, started PostgreSQL in Docker, created the tables and generated the API's schema and the visor's types. |
| `make dev` | Started the API and the visor; both reload when a file changes. |

## Next

- [Work with a coding agent](work-with-an-agent.md): ask for your first change.
- [Choosing your options](../choosing-your-options.md): sign-in, email, background jobs, an LLM
  agent, where the API runs.
- [Deploy](deploy.md), when you are ready.
