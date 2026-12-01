# Options and defaults

Every question the template asks, with its default. Which answers suit which project is in
[Choosing your options](../choosing-your-options.md); this page is the reference.

Pass an answer with `--data`, for example `--data auth=sessions`, when generating or
[updating](../guide/update.md) a project.

## All the questions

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
| `interface_language` | `en` | the visor's language as a BCP 47 tag (`es`, `pt-BR`): `<html lang>` and how dates are formatted (`en` as `18 Nov 2026`); the strings to translate are in `frontend/src/text.ts`; asked only with a visor |
| `with_database` | `true` | include PostgreSQL |
| `postgres_port` | `5434` | host port of the local PostgreSQL (asked only with a database) |
| `auth` | `none` | `none`, `sessions` (own accounts in PostgreSQL; needs the database), `oidc` (an external provider's tokens) |
| `email` | `none` | `none`, `smtp` (any provider; Mailpit locally; password reset with `sessions`; needs the database) |
| `jobs` | `none` | `none`, `postgres` (queued and periodic background jobs in PostgreSQL; needs the database) |
| `agent` | `none` | `none`, `pydantic_ai` (an LLM agent behind `POST /api/agent`, built with Pydantic AI) |
| `logfire_region` | `eu` | `eu`, `us`: the region of your Logfire account, which cannot change later; sets the MCP server through which agents see production |
| `type_checker` | `pyright` | `pyright`, `ty` |
| `api_deploy` | `render` | `render`, `fastapi_cloud`, `railway`, `vercel` |
| `api_public_url` | the platform's usual URL | where the visor's `vercel.json` proxies `/api` (asked only with a visor and a non-Vercel API); also the address `obs status` asks while it waits for a deploy (`PRODUCTION_URL` in `obs.py`) |

## What `auth: sessions` adds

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
  visor never handles a token. Any component reads the user and the sign-out with
  `useSignedIn()`. Playwright tests cover the form.

`none` stays the default: a project without accounts carries no security code, and
`copier update --defaults --data auth=sessions` adds it later.

## What `auth: oidc` adds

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
  `/api/messages` requires it. Any component reads the user (the provider's profile) and the
  sign-out with `useSignedIn()`. The tokens live in `sessionStorage`, readable by any script on
  the page, which is why `sessions` is the first choice for apps with personal data.
- **Tests** run offline: a test key signs the tokens and a fake provider serves its keys; Playwright
  answers the provider's requests itself.

## What `email: smtp` adds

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

## What `jobs: postgres` adds

Background work kept in the project's PostgreSQL, with no queue service (no Redis), in about 200
lines of plain SQL under `backend/src/<package>/jobs/`:

- **Queued jobs**: `queue.enqueue(conn, "task", {...})` inside the route's transaction (if the
  change rolls back, the job is never queued). `run_soon` tries to start it after the response;
  when the pool is busy, the job stays queued for a worker or the next tick.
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

## What `agent: pydantic_ai` adds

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

## What `docs: zensical` adds

A documentation site for the people who use the project, next to the README, built by
[Zensical](https://zensical.org): the static site generator from the team behind Material for
MkDocs, which is now in maintenance mode, and the one FastAPI's own documentation uses.

- **Pages** in `docs/` as Markdown, with a skeleton to fill in: home, getting started,
  architecture (with a diagram of the project's parts), API and deployment.
- **A short README.** The sections that make a default README long (accounts, background jobs,
  the deploy steps, handing work to agents, skills, commit style, template updates) become pages
  of the site, and the README keeps the start, the commands and a table that links to each page:
  about 60 lines instead of about 200. `zensical.toml` has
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

## The visor's language (`interface_language`)

The visor speaks English, and everything it says is in one file, `frontend/src/text.ts`: the
loading and error messages and, with sign-in, every string of the sign-in and password-reset
forms. The browser tests find the form's fields and buttons through the same strings, so
translating the visor is editing that file and nothing else.

`interface_language` (default `en`) sets the rest: `<html lang>` in `index.html` and `LOCALE`,
which formats dates and is the browser tests' locale. Any BCP 47 tag works (`es`, `pt-BR`); `en`
formats dates the British way (`18 Nov 2026, 10:05`). The template ships no translation: with
`--data interface_language=es` dates read in Spanish and the strings wait in `text.ts`.

## What each deploy target generates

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

## Defaults and versions that will change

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
