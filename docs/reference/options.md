# Options and defaults

Every question the template asks, with its default, and what each option adds to a project.

This page is the reference. To decide which answers suit your project, read
[Choosing your options](../choosing-your-options.md).

Pass an answer with `--data`, for example `--data auth=sessions`, when you generate a project or
when you [update](../guide/update.md) one. Every question has a default, so you only pass the
answers you want to change.

## All the questions

The first six name things. The rest decide what the project has and where it runs.

| Question | Default | Values |
| --- | --- | --- |
| `project_name` | `My Project` | one line of text |
| `project_slug` | from the name (`my-project`) | kebab-case: repository, CLI command, service names |
| `package_name` | from the slug (`my_project`) | Python package, at most 58 characters, excluding Python keywords and standard-library modules (`class`, `calendar`, `email`) |
| `env_prefix` | from the package (`MY_PROJECT_`) | prefix of the project's environment variables |
| `description` | `A FastAPI API with a React visor.` or `A Python API built with FastAPI.` without a visor | one sentence |
| `github_repo` | `your-github-user/<slug>` | `owner/name`; used for links, Logfire and Railway |
| `commit_style` | `gitmoji` | `gitmoji` (one emoji + English summary), `plain` (English summary without emojis); commits, PR titles and squash subjects |
| `docs` | `markdown` | `markdown` (the README), `zensical` (also a documentation site in `docs/`, published to GitHub Pages) |
| `with_frontend` | `true` | include the visor |
| `ui` | `tailwind` | `tailwind` (Tailwind CSS 4), `css` (one plain stylesheet); asked only with a visor |
| `visor` | `page` | `page` (one page: the example in a single component), `app` (several screens: React Router, query hooks typed from the API schema, one cache policy); asked only with a visor |
| `interface_language` | `en` | the visor's language as a BCP 47 tag (`es`, `pt-BR`): `<html lang>` and how dates are formatted (`en` as `18 Nov 2026`); the strings to translate are in `frontend/src/text.ts`; asked only with a visor |
| `with_database` | `true` | include PostgreSQL |
| `postgres_port` | `5434` | host port of the local PostgreSQL (asked only with a database) |
| `auth` | `none` | `none`, `sessions` (own accounts in PostgreSQL; needs the database), `oidc` (an external provider's tokens) |
| `email` | `none` | `none`, `smtp` (any provider; Mailpit locally; password reset with `sessions`; needs the database) |
| `jobs` | `none` | `none`, `postgres` (queued and periodic background jobs in PostgreSQL; needs the database) |
| `agent` | `none` | `none`, `pydantic_ai` (an LLM agent behind `POST /api/agent`, built with Pydantic AI) |
| `logfire_region` | `eu` | `eu`, `us`: the region of your Logfire account, which cannot change later; sets the MCP server through which agents see production |
| `type_checker` | `ty` | `ty`, `pyright` (required checker in CI) |
| `api_deploy` | `render` | `render`, `fastapi_cloud`, `railway`, `vercel` |
| `api_public_url` | the platform's usual URL | where the visor's `vercel.json` proxies `/api` (asked only with a visor and a non-Vercel API); also the address `obs status` asks while it waits for a deploy (`PRODUCTION_URL` in `obs.py`) |

## What each option adds, at a glance

None of these is on by default, so a new project carries only what it uses. Each has its own
section below.

| Option | To the API | To the visor | Elsewhere | Needs the database |
| --- | --- | --- | --- | --- |
| [`auth: sessions`](#what-auth-sessions-adds) | `auth/`: accounts, sessions and API keys, with one migration and CLI commands to manage them | A sign-in form and a sign-out button | | Yes |
| [`auth: oidc`](#what-auth-oidc-adds) | `auth/`: a verifier of an identity provider's tokens | Sign-in at the provider's page | The provider's settings, as environment variables | No. With one, each user gets a row |
| [`email: smtp`](#what-email-smtp-adds) | `mail.py`, and password reset with `auth: sessions` | "Forgot your password?", with `auth: sessions` | Mailpit next to the local PostgreSQL | Yes |
| [`jobs: postgres`](#what-jobs-postgres-adds) | `jobs/`: a queue, periodic tasks, a worker command and a tick route | | The workflow `jobs-tick.yml`, except on Railway | Yes |
| [`agent: pydantic_ai`](#what-agent-pydantic_ai-adds) | `agent/`: one agent behind `POST /api/agent` | | Three more skills for coding agents | No |
| [`visor: app`](#what-visor-app-adds) | Two more routes in the example: add a message, read one | Screens with their own addresses, query hooks typed from the API schema and one cache policy | | No. Without one, the example keeps its messages in memory |
| [`docs: zensical`](#what-docs-zensical-adds) | | | `docs/`, `zensical.toml`, `make docs`, a publishing workflow, and a shorter README | No |

`<package>` in the paths below is your project's Python package, such as `bus_stops`. `<PREFIX>`
is the prefix of its environment variables, such as `BUS_STOPS_`.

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

Outgoing email through SMTP. Every transactional provider offers it (Resend, Postmark, Amazon
SES, Brevo…), so there is no provider SDK and no lock-in:

- **Sending**: `backend/src/<package>/mail.py` builds plain-text messages and sends them with the
  standard library's `smtplib`, in a thread. Routes hand them to a background task, so the
  response never waits for the mail server. `send-test-email` checks the production settings.
- **Locally**: Mailpit, in `docker-compose.yml`, starts with PostgreSQL. It catches every message
  and shows it at http://localhost:8025. Nothing needs credentials or leaves your computer.
- **With `auth=sessions`**: password reset. `POST /api/auth/password-reset` emails a one-time
  code and answers the same whether or not the account exists. The code has 8 characters, is
  stored as a hash and is valid for an hour. An account gets three emails, then one every ten
  minutes. `/confirm` sets the new password and ends every session. Each guess spends the
  account's password attempts.
- **Visor** (with `auth=sessions`): "Forgot your password?" on the sign-in form asks for the
  code, then the new password; Playwright tests cover both steps.
- **Tests** replace the mailer (no SMTP server needed) and `smtplib` itself.

## What `jobs: postgres` adds

Background work kept in the project's PostgreSQL, with no queue service (no Redis). It is about
200 lines of plain SQL under `backend/src/<package>/jobs/`:

- **Queued jobs**: `queue.enqueue(conn, "task", {...})` runs inside the route's transaction, so
  if the change rolls back, the job is never queued. `run_soon` tries to start it after the
  response. When the pool is busy, the job stays queued for a worker or the next tick.
- **Retries**: workers claim jobs with `FOR UPDATE SKIP LOCKED` and a 5-minute lease, so a dead
  worker's job runs again. A failure retries five times with doubling delays, then stays for
  `jobs failed` and `jobs retry`.
- **Periodic tasks**: `Every(minutes=…)` or `Daily(at=…)`, in UTC. Each is queued once per
  period, however many instances or ticks there are.
- **Who runs them**: the API process itself (`JOBS_IN_PROCESS`), `jobs work` as a dedicated
  worker, and `/api/jobs/tick` (with `CRON_SECRET`) for a scheduler. The Railway profile assumes
  an always-on service for periodic work. Free services can sleep. On the other three targets,
  `.github/workflows/jobs-tick.yml` requests a tick every 10 minutes. Schedules can be delayed
  or skipped and can consume CI or hosting allowances.
- **Tests** against the real PostgreSQL: retries, leases, concurrent workers, one run per period,
  the tick and the CLI.

Delivery is at least once, so a task must be safe to repeat. A job that lasts more than a few
minutes wants a dedicated worker, which costs money on every target.

## What `agent: pydantic_ai` adds

The basics of an app that uses an LLM agent, in place from the first commit, under
`backend/src/<package>/agent/`, with [Pydantic AI](https://ai.pydantic.dev) (`pydantic-ai-slim`
with the Anthropic and OpenAI providers, light enough for serverless functions):

- **One agent** (`assistant.py`): instructions, an example tool (the current UTC time) and a
  typed output. Every run has limits: 8,000 tokens per model response, 5 model requests, 40,000
  tokens in all, and 2 minutes. It is built without a model, so the API starts without any key.
- **The model** comes from `<PREFIX>AI_MODEL`. The default is `anthropic:claude-opus-5-5`. It
  takes `anthropic:…`, `openai:…`, or `gateway/…` for the Pydantic AI Gateway. Other providers
  need their extra, such as `pydantic-ai-slim[groq]`. The key comes from the provider's own
  variable (`ANTHROPIC_API_KEY`…), also read from `backend/.env` on your computer.
- **`POST /api/agent`**: a question in, the typed answer out. It answers 503 until a key is set,
  422 past the limits, 504 past the time and 502 when the provider fails, without echoing the
  provider's message. With `auth` it needs a signed-in user. Without sign-in, set rate and
  spend limits before opting in to anonymous access with `<PREFIX>AGENT_ALLOW_PUBLIC=true`.
- **Logfire** traces each run, model request and tool call. AI content capture is off by default.
  Only enable `<PREFIX>AGENT_TRACE_CONTENT=true` after a privacy review.
- **Tests** never call a real model: `tests/conftest.py` blocks it. Pydantic AI's `TestModel`
  and `FunctionModel` cover the tool, the limits, a failing provider and the missing key.
- **Skills**: `building-pydantic-ai-agents`, `logfire-evals` and `logfire-gateway`, linked from the
  installed packages like the others.

There is no chat screen in the visor and no conversation history yet. The visor can call the
route through its typed client like any other, and history is a table away when the project
needs it.

## What `docs: zensical` adds

A documentation site for the people who use the project, next to the README. It is built by
[Zensical](https://zensical.org), the static site generator from the team behind Material for
MkDocs (now in maintenance mode), and the one FastAPI's own documentation uses.

- **Pages** in `docs/` as Markdown, with a skeleton to fill in: home, getting started,
  architecture (with a diagram of the project's parts), API and deployment.
- **A short README.** The sections that make a default README long become pages of the site:
  accounts, background jobs, the deploy steps, handing work to agents, skills, commit style and
  template updates. The README keeps the start, the commands and a table that links to each
  page: about 60 lines instead of about 200.
- **`zensical.toml`** has the title, the menu and the theme: light and dark, search, and an
  "edit this page" link.
- **Commands**: `make docs` serves the site with live reload. `make docs-build` builds it and
  fails on warnings such as a broken link. It is a step of `make check`, so the CI builds the
  site on every pull request that touches it.
- **Publishing**: `.github/workflows/docs.yml` deploys to GitHub Pages on every push to `main`
  that changes the site. Turning Pages on is one manual step. Until then the workflow builds
  and skips the deploy.
- **Dependencies**: `zensical` is in the backend's `dev` group. So it is locked in `uv.lock`,
  waits 7 days like every other release, and never reaches the production image.

`markdown` stays the default: a README is enough for most projects, and
`copier update --defaults --data docs=zensical` adds the site later.

## What `visor: app` adds

A starting point for an application: several screens, forms, and data that more than one screen
shows. `page`, the default, is one page: the example lives in a single component, `App.tsx`,
which fetches in a `useEffect`, and the visor has no library beyond React. `app` adds:

- **Screens with their own addresses.** `App.tsx` is the frame around every screen and the table
  of screens, one `<Route>` per address ([React Router](https://reactrouter.com)). An address
  with no screen gets `NotFound.tsx`. Vercel already serves `index.html` for every address, so a
  link to a screen works in production too.
- **Query hooks typed from the API schema.** `$api.useQuery('get', '/api/messages')` reads and
  `$api.useMutation('post', '/api/messages')` changes
  ([TanStack Query](https://tanstack.com/query) through `openapi-react-query`, over the same
  `openapi-fetch` client). Nobody writes a hook for a route, and a wrong path, parameter or field
  fails `make check`.
- **One cache policy**, in `src/api/queryClient.ts`. Every successful change refreshes what is on
  screen, so a form calls `mutate(…, { onSuccess })` only to clear or close itself. A request that
  got a 4xx is not retried; anything else gets one more try. Signing out empties the cache. With
  sign-in, so does a 401 to any query or change (an expired session, an access token the API does
  not accept), which also takes the visor back to signing in: no screen handles it.
- **The HTTP status of a failed request.** The query hooks pass on the body of the API's answer
  and drop its status. A middleware of the client copies the status into the body:
  `statusOf(error)` reads it, and `problem(error, { 409: text.nameTaken })` returns what the
  screen says (`src/api/errors.ts`).
- **The example as two screens.** A list of messages with a form that adds one, and one message
  at `/messages/:id`. For them the example API gains `POST /api/messages` and
  `GET /api/messages/{message_id}`; without a database each app instance keeps only its last
  50 messages in memory. Restarting loses those messages. Use PostgreSQL for persistence.
- **Tests.** Playwright covers the list, the form, the refresh after a change, a refused message
  (422), a missing one (404), an unknown address, with sign-in the return to signing in on a 401
  and, with `auth=sessions`, the empty cache after signing out. Vitest covers `errors.ts`, and
  pytest the two new routes.

With sign-in, the frame shows who is signed in and the sign-out. It reads them with
`useSignedIn()`, as any screen can.

`copier update --defaults --data visor=app` switches a project that still has the example screen
with no conflicts. A project that has replaced the example gets conflicts in the files it
changed, so there it is easier to add the libraries by hand, with a freshly generated `app`
project as the reference.

Not included: a form library, a component kit and a dialog. With `ui=tailwind`, a native
`<dialog>` needs the class `m-auto`, because Tailwind's reset removes the margin that centres it;
the project's `AGENTS.md` says so.

## The visor's language (`interface_language`)

Two things make up the visor's language, and they live in two places.

| What | Where | How to change it |
| --- | --- | --- |
| **What the visor says**: the loading and error messages and, with sign-in, every string of the sign-in and password-reset forms | One file, `frontend/src/text.ts`, in English | Translate that file. Nothing else. |
| **The language of the page and of its dates**: `<html lang>` in `index.html`, and `LOCALE`, which formats dates | The answer `interface_language`, `en` by default | `--data interface_language=es`. Any BCP 47 tag works, such as `es` or `pt-BR`. |

The browser tests find the form's fields and buttons through the strings of `text.ts`, and run
in the same `LOCALE`. So they follow a translation without a change.

The template ships no translation. With `--data interface_language=es`, dates read in Spanish
and the strings wait in `text.ts`. `en` formats dates the British way: `18 Nov 2026, 10:05`.

## What each deploy target generates

Only the files of the target you choose are generated. [Deploy](../guide/deploy.md) has the
steps for each.

| `api_deploy` | Files | Migrations run | Deployed commit read from |
| --- | --- | --- | --- |
| `render` | `backend/Dockerfile`, `render.yaml` | at API start-up (free plan has no pre-deploy) | `RENDER_GIT_COMMIT` |
| `fastapi_cloud` | `[tool.fastapi] entrypoint`, `.github/workflows/deploy-api.yml` | at API start-up | `backend/DEPLOYED_COMMIT`, written by the workflow |
| `railway` | `backend/Dockerfile`, `.railway/railway.ts` | Railway pre-deploy command | `RAILWAY_GIT_COMMIT_SHA` |
| `vercel` | root `vercel.json` (services), `.github/workflows/deploy.yml` with a database | in the deploy workflow, before deploying | `VERCEL_GIT_COMMIT_SHA` |

Every project also reads its own `<PREFIX>COMMIT` first.

Four details that apply across targets:

- **One domain, no CORS.** With a visor, `frontend/vercel.json` deploys it to Vercel and proxies
  `/api` to the API. With `vercel`, visor and API share one project and one domain.
- **No caching by default.** API responses carry `Cache-Control: no-store` unless a route sets
  its own. `frontend/vercel.json` also sends `x-vercel-enable-rewrite-caching: 0` for `/api`:
  Vercel projects created since 2026-04-06 otherwise let its CDN cache what a proxied API
  returns.
- **An origin secret, optional.** A `routes` rule of `frontend/vercel.json` adds
  `x-origin-secret`, from the Vercel variable `ORIGIN_SECRET`, to every proxied request. With
  the same value in `<PREFIX>ORIGIN_SECRET`, the API refuses `/api` requests that skip Vercel.
  Set both or neither.
- **Railway as code.** Railway uses `.railway/railway.ts` because its `railway.json` and
  `railway.toml` format is deprecated and stops being read on 2026-12-01.

## Python editor and CI checker

New projects use **ty 1.4.0** in VS Code and as the single required Python type checker.
This version was released on 10 December 2026 and clears the seven-day dependency delay.
The editor and CI use the same `backend/uv.lock`. CI fails on warnings. Ruff also requires
parameter and return annotations. [ty on PyPI](https://pypi.org/project/ty/1.4.0/)

Copier keeps an existing `type_checker=pyright` selection. To move it to ty, start with a clean
checkout, run `copier update --defaults --data type_checker=ty`, review the changes, run
`make setup` and `make check` and commit the regenerated lock and contracts together.
[How the tools were evaluated](engineering-review.md)

## Defaults and versions that will change

Keep `api_deploy=render` as the default. It supports a Docker image and
[Frankfurt](https://render.com/docs/regions). The [pre-deploy command](https://render.com/docs/deploys)
requires a paid service, so the template also supports migrations during startup.

Revisit `fastapi_cloud` when an EU region, a Dockerfile or a separate migration step and
rollback support are confirmed for the target plan. [Usage pricing](https://fastapicloud.com/pricing/)
is published. The [rollback guide](https://fastapicloud.com/docs/builds-and-deployments/rollbacks/)
describes the workflow while the pricing table still labels it “Soon”. Check the account and
test recovery. [Gradual migrations](https://fastapicloud.com/docs/builds-and-deployments/database-migrations/)
need to support both application versions during a rollout.

**Python 3.15** is pinned across the runtime, editor, CI, Docker, the standard-library name
validator and the installed skill links. Vercel added [3.15 support](https://vercel.com/changelog/python-3-15-is-now-available-on-vercel)
in December 2026. FastAPI Cloud uses the [project’s Python requirement](https://fastapicloud.com/docs/builds-and-deployments/install-dependencies/).
Run `make setup` after an upgrade to rebuild the environment and refresh `backend/uv.lock`.

One database upgrade is pending.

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
  then. `make schema-check` catches any difference in the generated types. With `visor=app` the
  visor also depends on `openapi-react-query` 0.5, from the same family and in the same state;
  the fork publishes its successor as `openapi-typesafe-react-query`. Move the three together.
