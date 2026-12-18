# Deploy

Generating and checking a project needs no account, and nothing in the template creates cloud
resources. Deploying needs a few one-time steps: accounts, secrets and protecting `main` on
GitHub. After that, merging into `main` deploys.

This page is the overview. Your project's README, under "Deploy", repeats the steps that apply
to it, with its own names filled in.

!!! warning "Ask before an agent creates anything"

    An agent can run most of these steps for you. Each one creates a service or stores a secret
    in an account of yours, so give the go-ahead for each.

## What runs where

=== "Render, Railway or FastAPI Cloud"

    The visor is on Vercel. It forwards every `/api` request to the API, so the browser sees one
    domain.

    ```mermaid
    flowchart TD
        browser(["Browser"])
        vercel["Vercel<br/>the visor"]
        api["Render, Railway or FastAPI Cloud<br/>the API"]
        neon[("Neon<br/>PostgreSQL")]
        logfire["Logfire"]
        browser --> vercel
        vercel -- "forwards /api" --> api
        api --> neon
        vercel -. "browser errors" .-> logfire
        api -. "traces" .-> logfire
    ```

=== "Vercel"

    One Vercel project holds the visor and the API. The API runs as Python functions.

    ```mermaid
    flowchart TD
        browser(["Browser"])
        subgraph vercel["One Vercel project, one domain"]
            visor["The visor"]
            api["The API<br/>Python functions"]
        end
        neon[("Neon<br/>PostgreSQL")]
        logfire["Logfire"]
        browser --> visor
        visor -- "/api" --> api
        api --> neon
        visor -. "browser errors" .-> logfire
        api -. "traces" .-> logfire
    ```

What happens when a pull request merges into `main`:

| `api_deploy` | Who deploys the API | When migrations run |
| --- | --- | --- |
| `render` | Render, once the CI has passed | When the API starts |
| `railway` | Railway, once the CI has passed ("Wait for CI") | Before the deploy, as Railway's pre-deploy command |
| `fastapi_cloud` | The workflow `deploy-api.yml` after CI passes on the current `main` | When the API starts |
| `vercel` | The workflow `deploy.yml` with a database; Vercel's Git integration without one | In the workflow, before the code goes live |

When the API is elsewhere, Vercel deploys the visor when a push to `main` changes it. With the
`vercel` target, the visor and the API deploy together.

The two deployment workflows recheck the tip of `main` after waiting for the deployment slot.
An older CI run that finishes late skips deployment. A manual run also requires the current
`main`. For a rollback, verify schema compatibility before deploying a reviewed revert.

## 1. For every project

### Neon, with a database

Create a project in an EU region (`aws-eu-central-1`). Copy two connection strings from
"Connect":

| Connection string | Use it for |
| --- | --- |
| **Direct** | Render, Railway, FastAPI Cloud, and migrations |
| **Pooled** (the host has `-pooler`) | The API on Vercel |

### Supabase as PostgreSQL

Use the same `DATABASE_URL` and the existing SQL history. For migrations use a direct connection
or the shared session pooler on port 5432. The transaction pooler on 6543 cannot retain the
session advisory lock. Before applying SQL, disable the Data API if only FastAPI should expose
the data. The [provider comparison](../reference/engineering-review.md#neon-or-supabase) covers
authorization, branches, preview isolation and runtime connections.

### Logfire

Logfire is how the coding agent sees production. Create a project in the region you answered
(`logfire_region`). An account stays in the region where it signed up.

If Logfire offers a prompt to paste to your coding agent, skip it: the project is already
instrumented. Create these four things:

| Create | Where it goes | What it is for |
| --- | --- | --- |
| A **write token** | `LOGFIRE_TOKEN` on the API's platform | The API sends its traces. |
| A **read token** | `~/.config/<slug>/logfire-read-token` on your computer, or the variable `LOGFIRE_READ_TOKEN` | `obs status` reads the traces. |
| A **frontend application** | Its token as `VITE_LOGFIRE_TOKEN` and the region's URL as `VITE_LOGFIRE_BASE_URL`, in Vercel | The visor reports browser errors. |
| **Access for the agent** | Sign in once: `/mcp` in Claude Code, `codex mcp login logfire` in Codex | The agent asks Logfire through its MCP server. |

A cloud session cannot sign in through a browser. It uses a read-only API key instead, and your
project's README says where the key goes.

### GitHub

Protect `main`: require pull requests and the checks `Backend` and `Frontend`, and optionally allow
auto-merge (Settings → General → "Allow auto-merge"). This is what lets a pull request merge
itself when the checks pass, and never when they fail.

### Only if you chose the option

| Option | What to do |
| --- | --- |
| `auth: sessions` | Create the first administrator against the production database, with the project's CLI (`users create --admin`). There is no sign-up page. |
| `auth: oidc` | Create an application for the API at your identity provider, and one for the visor. Set the issuer and the audience on the API's platform, and the `VITE_OIDC_*` variables in Vercel. |
| `email: smtp` | An SMTP provider with your sending domain verified. Set its `SMTP_*` settings and `EMAIL_FROM`, with the project's prefix, on the API's platform. `send-test-email` checks them. |
| `jobs: postgres` (except on Railway) | A `CRON_SECRET` on the API's platform and in GitHub, and the repository variable `API_URL`. The workflow `jobs-tick.yml` then runs every 10 minutes. |
| `agent: pydantic_ai` | The model provider's key on the API's platform: `ANTHROPIC_API_KEY` for the default model, or the variable of the provider in `<PREFIX>AI_MODEL`. For anonymous access, enforce rate and spend limits before setting `<PREFIX>AGENT_ALLOW_PUBLIC=true`. Keep AI trace content disabled unless specifically approved. |
| `docs: zensical` | In the repository's Settings → Pages, choose "GitHub Actions" as the source. GitHub Pages is public; a private repository needs a paid plan. |

## 2. For your target

=== "Render (default)"

    1. In Render: New → Blueprint → your repository. Render reads `render.yaml`.
    2. Set `DATABASE_URL` (Neon, direct) and `LOGFIRE_TOKEN` when it asks.

    The free plan sleeps after 15 idle minutes. The first request after that takes about a
    minute.

=== "FastAPI Cloud"

    From `backend/`:

    1. `uv run fastapi login`.
    2. `uv run fastapi deploy`, once, to create the app.
    3. `uv run fastapi cloud setup-ci --secrets-only`. It stores `FASTAPI_CLOUD_TOKEN` and
       `FASTAPI_CLOUD_APP_ID` in GitHub.
    4. `uv run fastapi cloud env set --secret` for `DATABASE_URL` (Neon, direct) and
       `LOGFIRE_TOKEN`, and `uv run fastapi cloud env set` for `<PREFIX>ENVIRONMENT`
       (`production`).

=== "Railway"

    Install the [Railway CLI](https://docs.railway.com/cli). Then, from the repository root:

    1. `npm install --prefix .railway`.
    2. `railway login`, then `railway link`.
    3. `railway config plan`, then `railway config apply`.
    4. In the dashboard: set `DATABASE_URL` (Neon, direct) and `LOGFIRE_TOKEN`, generate a
       public domain, and turn on "Wait for CI". With PostgreSQL jobs, use a service that stays
       awake for periodic tasks. [Free services can sleep](https://railway.com/pricing).

=== "Vercel"

    1. Import the repository at <https://vercel.com/new>, with the repository root as the root
       directory. Vercel reads `vercel.json`.
    2. Set `DATABASE_URL` (Neon, **pooled**) and `LOGFIRE_TOKEN` using separate databases and credentials for Production and Preview.
    3. With a database, production deploys come from `deploy.yml`, which migrates first. Run
       `vercel link` and add the repository secrets `DATABASE_URL` (Neon, **direct**),
       `VERCEL_TOKEN`, `VERCEL_ORG_ID` and `VERCEL_PROJECT_ID`.

### The visor, when the API is not on Vercel

1. Import the repository at <https://vercel.com/new>, with `frontend` as the root directory.
2. Set `VITE_LOGFIRE_TOKEN` and `VITE_LOGFIRE_BASE_URL`.
3. Check the API's address in `frontend/vercel.json`. It was generated as the platform's usual
   address for your project. If the real one differs, write it there.

**Recommended: an origin secret.** It makes the API refuse `/api` requests that did not come
through the visor's proxy. Give Vercel Production and the production API the same value in
`ORIGIN_SECRET` and `<PREFIX>ORIGIN_SECRET` respectively. Point previews at a separate test API
with its own secret, or keep previews disabled. This secret is separate from user authentication.

## 3. Check that it is live

After the first merge into `main`, ask your agent whether the commit is live and without errors.
It looks in Logfire. From a terminal:

```bash
cd backend && uv run <slug> obs status --commit <sha> --wait 15
```

It reads the traces in Logfire and waits up to 15 minutes for that commit. Its exit code is the
answer:

| Exit code | Meaning |
| --- | --- |
| `0` | The commit is deployed and serving without errors. |
| `1` | The commit is deployed, and there are errors since the deploy. |
| `2` | The commit did not show up in time. The message says what production answered and where to look. |
| `3` | There is no read token on this computer. |

An error is an unhandled exception or a 5xx response. A 4xx does not count: the 401 a signed-out
visitor gets is the API answering as designed.

!!! note "Why it also asks `/api/healthz`"

    Logfire only knows a version that has sent a trace. A deployment nobody has called yet has
    sent none. So while it waits, `obs status` asks production's own `/api/healthz`, which
    answers with the commit it runs.

    It asks the address in `PRODUCTION_URL`, in `backend/src/<package>/obs.py`. That address was
    generated as the platform's usual one for your project: `https://<slug>.vercel.app` for the
    `vercel` target, the answer `api_public_url` for the others. Once the API is deployed, write
    the real address there if it is another one.

## Next

- Not sure which target fits? [Choosing your options](../choosing-your-options.md#api_deploy-where-the-api-runs)
  compares them.
- The files each target generates are in
  [Options and defaults](../reference/options.md#what-each-deploy-target-generates).
- `obs status` says the commit is not deployed? [If something fails](troubleshooting.md) has the
  three usual causes.
