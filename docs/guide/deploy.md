# Deploy

Generating and checking a project needs no account, and nothing in the template creates cloud
resources. Deploying needs a few one-time steps: accounts, secrets and protecting `main` on
GitHub. After that, merging into `main` deploys.

The generated project's README, under "Deploy", repeats the steps that apply to it with its own
names filled in. This page is the overview.

!!! warning "Ask before an agent creates anything"

    An agent can run most of these steps for you, but each one creates a service or stores a
    secret in an account of yours. Give the go-ahead for each.

## 1. For every project

| Service | What to do |
| --- | --- |
| **Logfire** | Logfire is how the coding agent sees production. Create a project in the region you answered (`logfire_region`; an account stays in the region where it signed up). Put a write token as `LOGFIRE_TOKEN` on the API's platform and a read token in `~/.config/<slug>/logfire-read-token` for `obs status`. For browser errors, a frontend application's token and regional URL as `VITE_LOGFIRE_TOKEN` and `VITE_LOGFIRE_BASE_URL` in Vercel. For the agent, sign in once to the MCP server the project declares: `/mcp` in Claude Code, `codex mcp login logfire` in Codex. A cloud session cannot sign in through a browser: it uses a read-only API key, and the project's own deploy steps say where it goes. |
| **Neon** (with a database) | Create a project in an EU region (`aws-eu-central-1`). Use the direct connection string for Render, Railway, FastAPI Cloud and migrations; the pooled one (`-pooler`) for Vercel. |
| **GitHub** | Protect `main` with the required checks `Backend` and `Frontend`, and allow auto-merge. |

Only if you chose the option:

| Option | What to do |
| --- | --- |
| `email: smtp` | An SMTP provider with your sending domain verified, and its `SMTP_*` settings plus `EMAIL_FROM` (with the project's prefix) on the API's platform. |
| `agent: pydantic_ai` | The model provider's key on the API's platform: `ANTHROPIC_API_KEY` for the default model, or the variable of the provider in `<PREFIX>AI_MODEL` (`OPENAI_API_KEY`, `PYDANTIC_AI_GATEWAY_API_KEY`). Set a spending limit at the provider. |
| `jobs: postgres` (except on Railway) | A `CRON_SECRET` on the API's platform and in GitHub, and the repository variable `API_URL`, for `jobs-tick.yml`. |
| `docs: zensical` | In the repository's Settings → Pages, choose "GitHub Actions" as the source. GitHub Pages is public; a private repository needs a paid plan. |

## 2. For your target

=== "Render (default)"

    New → Blueprint → the repository; set `DATABASE_URL` and `LOGFIRE_TOKEN` when asked.

=== "FastAPI Cloud"

    1. `fastapi login`.
    2. A first `fastapi deploy` from `backend/`.
    3. `fastapi cloud setup-ci --secrets-only`, which creates the GitHub secrets
       `FASTAPI_CLOUD_TOKEN` and `FASTAPI_CLOUD_APP_ID`.
    4. `fastapi cloud env set` for `DATABASE_URL`, `LOGFIRE_TOKEN` and `<PREFIX>ENVIRONMENT`.

=== "Railway"

    1. `npm install --prefix .railway`.
    2. `railway link`.
    3. `railway config apply`.
    4. In the dashboard: `DATABASE_URL`, `LOGFIRE_TOKEN`, a public domain and "Wait for CI".

=== "Vercel"

    For the visor of any project, or the whole project with the `vercel` target.

    1. Import the repository: root `frontend` for the visor alone, the repository root for the
       `vercel` target.
    2. Set the environment variables `LOGFIRE_TOKEN`, `VITE_LOGFIRE_TOKEN` and
       `VITE_LOGFIRE_BASE_URL`.
    3. For `vercel` with a database: `DATABASE_URL` (pooled), plus the GitHub secrets of
       `deploy.yml` (`DATABASE_URL` direct, `VERCEL_TOKEN`, `VERCEL_ORG_ID`,
       `VERCEL_PROJECT_ID`).
    4. With a non-Vercel API, check the API URL in `frontend/vercel.json`.

## 3. Check that it is live

After the first merge into `main`, ask your agent whether the commit is live and without
errors: it looks in Logfire. From a terminal:

```bash
cd backend && uv run <slug> obs status
```

It reads the traces in Logfire and says whether the latest commit is deployed and serving
without errors. An error is an unhandled exception or a 5xx response: a 4xx, such as the 401 a
signed-out visitor gets, does not count.

With `--commit <sha> --wait 15` it waits for that commit. Logfire only knows a version that has
sent a trace, and a deployment that nobody has called yet has sent none, so while it waits
`obs status` asks production's own `/api/healthz`. The address it asks is `PRODUCTION_URL` in
`backend/src/<package>/obs.py`, generated as the platform's usual address for the project
(`https://<slug>.vercel.app` for the `vercel` target, the answer `api_public_url` for the
others): once the API is deployed, write the real address there if it is another one.

Which target fits which project is in [Choosing your options](../choosing-your-options.md), and
the files each target generates are in [Options and defaults](../reference/options.md).
