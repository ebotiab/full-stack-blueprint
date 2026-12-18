# Engineering review for Python projects

Reviewed **18 December 2026** against template commit `9b1c3a2` and fresh local generations.
This review assumes one developer directing coding agents, a Python HTTP API and optional
PostgreSQL and browser clients. The developer owns the product decisions, risk tolerance and
release permissions. Code, tests, documentation and verification can all be delegated.

## Should I use it?

| Project | Start here | Cost to watch |
| --- | --- | --- |
| A small stateless API, webhook or prototype | `--data with_frontend=false --data with_database=false` | Git, Bash, Make and uv suffice locally. There are still deploy files and observability dependencies. |
| A persistent Python service with other clients | `--data with_frontend=false` | PostgreSQL integration tests need a real disposable database. Budget connections across instances. |
| An internal tool or product with a browser | Start with the page. Select `visor=app` for several screens, mutations and a shared cache. | Node, browser tests and the generated client add setup and review time. |
| A product that itself calls a model | Add `agent=pydantic_ai` and choose authentication, quotas and a privacy policy. | Provider charges, privacy, output quality and abuse prevention need their own tests. |
| A library, notebook, one-off script or training pipeline | Start with a smaller Python package. | HTTP, deployments and a browser contract add little. |
| A product centered on editable admin forms and conventional relational CRUD | Compare Django’s integrated admin, ORM and migrations before adopting this template. | Building the equivalent admin, permissions and schema tools here is real product work. [Django admin](https://docs.djangoproject.com/en/stable/ref/contrib/admin/) |

The value is a repeatable starting state. Ask for the first product behavior instead of spending
a session specifying installation, layout, test fixtures, CI and release wiring. Choosing only
needed options reduces the amount of generated code the agent must navigate. The template does
not remove the need to decide what users can access, what data to retain or how to recover it.

## What changed and why

| Priority | Finding in the starting point | Decision and verification |
| --- | --- | --- |
| Startup | A fresh lock selected FastAPI 0.167.0 with Logfire 6.2.0. The process failed during ASGI startup when Logfire accessed `request.scope` with no request. HTTP-only tests missed this. | Reproduced on Python 3.14 and 3.15. Keep FastAPI at `>=0.165.2,<0.166` for now. `test_instrumented_startup` exercises lifespan even without a database. Lift the cap after the integration passes. FastAPI introduced lifespan dependencies in [0.166.0](https://fastapi.tiangolo.com/release-notes/). |
| Docker | A private checkout (`umask 077`) built an image whose unprivileged user could not import the editable package or read `pyproject.toml`. | Install a wheel with `uv sync --locked --no-editable` and give the runtime read access to package metadata. Test the production image with restricted source permissions. Mount a trusted CA bundle only during the Docker build if a proxy requires it. |
| Local startup | The Railway profile reached PostgreSQL while the temporary initialization server was shutting down. | Wait for TCP readiness on loopback. The temporary server answers only on its Unix socket. Give disposable Compose runs separate container names. |
| Example state | In the multi-screen example without PostgreSQL every application in the same process shared an unbounded list. | Each instance now holds its 50 most recent messages. An API test verifies eviction, IDs and isolation across app instances. Use a database for persistence and multiple workers. |
| Data | The developer’s shell could redirect `make migrate` or a cloud bootstrap to an external database. A transaction pooler can release the session holding the migration lock. | Force the local checkout’s URL in local targets. Reject known Neon and Supabase transaction endpoints before migrating. Validate numbers and all existing checksums before pending SQL runs. See `scripts/check-worktree-databases.sh` and `test_database.py`. |
| Spend and privacy | With no sign-in, a provider key alone could enable anonymous calls. Model content was traced by default. | Opt in separately to public access and content tracing. Offline tests verify both defaults. Set rate limits per identity, a provider budget and retention rules before public use. A per-run token limit does not cap total spend. |
| Parallel work | A global PostgreSQL restart and a global npm upgrade could affect other sessions. Re-running setup could hide a stale contract. | Use Docker or a private local cluster, a user-local npm fallback and a locked bootstrap that preserves the contract. CI resumes with a deliberately stale schema. |
| Delivery | The agent could interpret a task as permission to deploy. Deploy jobs exposed credentials beyond the consuming steps and a Vercel command resolved `latest`. | Separate implementation, publication and deployment. Require the current tip of `main` in production workflows, scope secrets to steps and pin the Vercel CLI. A slow CI run can finish after a newer one. Maintain branch and environment protections independently. [GitHub secure use](https://docs.github.com/en/actions/reference/security/secure-use) |

## Architecture and tool choices

**Keep a modular monolith.** One Python package, one deployable application and optional worker
processes suit this workload. Organize product code by feature as the existing `auth/` and `jobs/`
packages do. Compose FastAPI routers in `api/main.py`. Keep validation and HTTP responses at the
edge. Extract a typed application function when a rule is shared by HTTP, a job or the CLI.
Keep SQL near the feature and pass in a connection. Enclose related writes and job enqueueing
in one transaction. Give external calls timeouts and keep them outside the transaction.
Split a service only when independent scaling, isolation or ownership justifies the operational
cost. [FastAPI routers](https://fastapi.tiangolo.com/tutorial/bigger-applications/)

**Keep asyncpg and explicit SQL when PostgreSQL is the target.** A reviewer can inspect
authorization predicates, indexes and transaction boundaries in the diff. The trade-off is that
ty cannot verify SQL strings or the keys in a returned row. Exercise queries with PostgreSQL
fixtures and review query plans for important paths. For an existing mapped domain, multiple
SQL dialects or complex relationship management, consider SQLAlchemy and Alembic together.
Use a [session per task](https://docs.sqlalchemy.org/en/21/orm/session_basics.html) and
[review generated migrations](https://alembic.sqlalchemy.org/en/latest/autogenerate.html).
Running two migration histories in one project would make upgrades harder to verify.

**Use async for waiting.** Never block the event loop with a synchronous client or expensive
CPU work. The password implementation already runs hashing in a thread. For sustained CPU work,
use a separate worker. The optional PostgreSQL queue uses leases and retries, so handlers need
idempotency keys for external side effects. Add a dedicated broker when measured throughput,
isolation or delivery requirements justify it. [Async design](../concepts/why-async.md)

**Keep Python 3.15 consistent** across uv, CI, Docker, the editor and library skills. Vercel
added [Python 3.15](https://vercel.com/changelog/python-3-15-is-now-available-on-vercel)
and FastAPI Cloud documents [version selection](https://fastapicloud.com/docs/builds-and-deployments/install-dependencies/).
Each [uv release has a fixed interpreter catalog](https://docs.astral.sh/uv/concepts/python-versions/).
`make doctor` checks for a locally installed or downloadable stable 3.15 interpreter. Upgrade uv if
it cannot find one. Rebuild the virtual environment on upgrade. Commit `uv.lock` and use [locked verification](https://docs.astral.sh/uv/concepts/projects/sync/).
The seven-day release delay reduces exposure to newly published packages. It cannot replace
security monitoring. Review critical fixes immediately and document approved exceptions.

**Use ty alone for Python type checking on new projects.** Astral released [ty 1.0](https://astral.sh/blog/ty-1.0)
on 1 December. The exact [1.4.0](https://pypi.org/project/ty/1.4.0/) pin keeps editor and CI in
sync within the release delay. Preserve saved Pyright profiles. A project relying on a mypy plugin
or special stubs should run representative code through ty before switching.
[Migration differences](https://docs.astral.sh/ty/coming-from-mypy-or-pyright/)

In a disposable generated project I compared the original ty 1.1.0 and Pyright 1.1.414, then
repeated the probes with the selected ty. Both tools caught five deliberately broken cases.
They caught a wrong route return type, nullable access, a missing required Pydantic field, a
missing `await` and incompatible values unpacked into a model. Neither configuration required a
function like `def unknown(value): return value.name` to be annotated. Enable Ruff `ANN0` and
`ANN2` to cover missing parameter and return types. Keep Pydantic for runtime validation and
pytest against a real database for logic and SQL. This small probe does not establish parity
for all Python programs. [Ruff rules](https://docs.astral.sh/ruff/rules/)

**Decide where telemetry goes.** Keep Logfire for the current release checks and read-only
diagnostics. The instrumentation can also export to an
[OpenTelemetry collector](https://pydantic.dev/docs/logfire/guides/alternative-backends/).
The existing `obs status` query and MCP setup depend on Logfire. Replace those when switching.
Review environment-provided exporters, sampling, retention and access. Keep request bodies,
authorization headers, personal data and model content out of routine traces.

**Track the HTTP client transition.** [HTTPX2](https://pydantic.dev/docs/httpx2/get-started/migration/)
has a familiar API and [Starlette supports it](https://starlette.dev/release-notes/). The
installed Logfire 6.2.0 query client imports `httpx` by name. Dropping that package now would
break `obs status` on the minimal profile. Keep the direct requirement until the query client
can migrate. When switching, test the OIDC key transport, CLI error handling and browser
authentication flows. HTTPX2 already resolves transitively in the Pydantic AI profile.

**Choose the deployment by runtime constraints.** Keep Render for the default Docker example
in Frankfurt. Railway supports a migration step and its [infrastructure definition](https://docs.railway.com/infrastructure-as-code/reference#replicas)
can live in the repository. Its [free services](https://railway.com/pricing) can sleep.
On Vercel, isolate the migration job and budget connections per replica. On FastAPI Cloud,
confirm the deployment region and rollback support before relying on them.
[Deployment criteria](options.md#defaults-and-versions-that-will-change) explain the remaining
checks. For these last two GitHub deployment workflows, a simulated branch lookup accepted the
current revision and blocked both a stale revision and a failed lookup.

**Keep the browser optional.** FastAPI owns OpenAPI. Regenerate it and the typed client together
with `make types`. TypeScript, Vitest and Playwright check different failure modes. Browser tests
mock the API, so add a real HTTP smoke test through staging for the first valuable workflow,
including cookies or OIDC redirects and the deployed proxy. The upstream [maintenance notice](https://github.com/openapi-ts/openapi-typescript/issues/2874)
makes the existing generator a migration priority. Its [successor](https://github.com/openapi-typesafe/openapi-typesafe)
is still a release candidate. Keep the existing CLI pin while testing replacement of the generator,
client and query wrapper together. The isolated `npx` install still resolves transitive dependencies
outside the application lockfile. Prewarm it for network-restricted builds.
For a project starting with a generated SDK, [FastAPI documents Hey API](https://fastapi.tiangolo.com/advanced/generate-clients/).
Switching this template also changes client calls, error handling and query hooks. Benchmark a
representative authenticated feature and count files and generated code before replacing them.

## Neon or Supabase

Keep PostgreSQL 18 as the local and CI baseline while 19 is at its initial release. Verify
the target major version, required extensions and restore procedure before moving.
[PostgreSQL support policy](https://www.postgresql.org/support/versioning/)

| Need | Neon | Supabase |
| --- | --- | --- |
| Python owns business rules and authentication | Default deployment example. A standard PostgreSQL URL is enough. | Also viable today with a PostgreSQL URL. No Supabase client is needed. |
| Safe isolated data for agents | Use a [schema-only branch](https://neon.com/docs/guides/branching-schema-only) or rebuild from migrations. A normal branch can copy sensitive rows. | [Preview branches](https://supabase.com/docs/guides/deployment/branching) start without production data by default. Seed synthetic fixtures. |
| Migrations, long-running API and CLI | Use a direct URL. Neon’s [transaction pooler](https://neon.com/docs/connect/connection-pooling) cannot hold session advisory locks across transactions. | Use direct connections or the shared session pooler on 5432 for IPv4. Check [connection modes](https://supabase.com/docs/guides/database/connecting-to-postgres). |
| Short-lived Vercel instances | Use the pooled runtime URL and a direct migration URL. | The shared transaction pooler on 6543 needs the runtime statement cache disabled, as generated for Vercel. Use a separate direct or session URL for the migration job. |
| Managed products | Evaluate the services you need and the cost of a branch per preview. | Worth evaluating when combining Auth, Storage, Realtime or the Data API. Adopting those changes the authorization and access model. [Supabase products](https://supabase.com/docs) |

**Supabase setup matters.** For a Python-only boundary, disable the Data API before applying
the template’s SQL. It creates private tables in `public`, including auth data when selected.
If exposing a second API, isolate those tables first. Review schema grants, function privileges,
RLS and cross-user tests. A FastAPI dependency cannot guard a separate data endpoint.
[Securing the Data API](https://supabase.com/docs/guides/api/securing-your-api)

Use a single source of schema history. For a provider trial start with an empty isolated database,
apply all migrations twice, test concurrency and CRUD, check grants, measure cold and warm latency
and total connections, and rehearse a restore. Check regional availability, downtime tolerance,
backup retention, egress and cost with realistic load. Run destructive pytest fixtures only on
the marked local test database. Provider-specific URL checks cover known hostnames, so verify
the actual pool mode for custom domains. No hosted database or production deployment was used
in this review.

## Agent memory and long tasks

[Claude Code Projects](https://code.claude.com/docs/en/claude-projects) coordinates related
threads and can route follow-ups to an existing one. It is in public beta. [Codex persistent mode](https://openai.com/index/introducing-gpt-6-3-astra/)
gives one request a longer execution window. Neither property guarantees a particular duration,
a shared filesystem or the right to deploy. [Codex goals](https://developers.openai.com/cookbook/examples/codex/using_goals_in_codex)
belong to a thread. Keep the project usable when the thread or provider changes.

The split follows [OpenAI’s repository practices](https://openai.com/index/harness-engineering/)
and [Anthropic’s work on long-running agents](https://www.anthropic.com/research/effective-harnesses-for-long-running-agents).
Give each task a verifiable outcome and a bounded budget. Make progress recoverable from the
repository and a short handoff. For teams scheduling many tasks, an external coordinator such
as [Symphony](https://openai.com/index/open-source-codex-orchestration-symphony/) can turn issue
states into work assignments. For one developer, start with a single queue reader and one
isolated checkout per writer. Introduce a scheduler only when recurring work justifies its
permissions, concurrency limits and cleanup costs.

| Information | Place | Lifetime |
| --- | --- | --- |
| Build commands, constraints and the map | `AGENTS.md`, imported by `CLAUDE.md` | Every session |
| Procedures and detailed conventions | `.agents/skills/` and `.agents/guides/` | Only when relevant |
| Why a lasting choice was made | One reviewed Markdown decision under `notes/` with date, evidence and reversal condition | Until superseded |
| Goal, owner, tested SHA, remaining budget, blocker and next action | Per-task checkpoint in the issue, PR or handoff using `continue-work` | Replace at milestones, archive on completion |
| Current truth | Code, tests, contract, lockfiles, Git diff and CI | Verify again after a handoff |

**Obsidian is an optional editor.** Open `notes/` as a vault, leave community plugins off and
use [standard Markdown links](https://obsidian.md/help/links). Git carries reviewed files to
other machines. The local index and workspace settings stay out of version control.
[How Obsidian stores data](https://obsidian.md/help/data-storage) explains the distinction.
No plugin, embedding service or second sync channel is needed. A private note on a laptop is
invisible to a cloud session. Never grant an agent access to a personal vault for project context.

### Measured instruction footprint

Same project name and settings, comparing the original checkout and this revision. The measure
is the rendered root `AGENTS.md` alone using `js-tiktoken@1.0.21` with `o200k_base`. The last
column adds the new backend guide for a session that needs it.

| Profile | Before, bytes | Now, bytes | Before, tokens | Now, tokens | Now with backend guide, tokens |
| --- | ---: | ---: | ---: | ---: | ---: |
| API only, no database | 21,250 | 8,309 | 5,131 | 1,849 | 2,184 |
| Default | 27,971 | 8,805 | 6,862 | 1,980 | 2,933 |
| Expanded | 35,102 | 8,980 | 8,721 | 2,019 | 3,939 |

The expanded profile uses Railway, sessions, SMTP, PostgreSQL jobs, Pydantic AI, Zensical,
`visor=app` and the Pyright compatibility profile. The template CI limits the entry point
to 180 lines and 12 KiB, leaving room below the [Codex default](https://developers.openai.com/codex/guides/agents-md/).
This follows [Claude Code’s context guidance](https://code.claude.com/docs/en/memory) and
[on-demand skill loading](https://developers.openai.com/codex/skills/).

These counts exclude tool output, skill descriptions, caching, retries and the agent’s other
instructions. They do not measure a full task or prove savings against an empty repository.
For that comparison, repeat one vertical feature with identical acceptance tests and model
settings in fresh sessions. Count total input, cached and output tokens, minutes to passing tests,
review corrections and failed runs. Include setup cost and compare only completed features.

## How to verify the template

The matrix samples the option combinations most likely to interact. Run these commands from
the template checkout with Git, Copier, uv, Node, npm, Docker and an available browser. Use
an unused output directory for each run. The first command exercises a Python-only project.

```bash
scripts/check-combination.sh /tmp/blueprint-api --data with_frontend=false --data with_database=false
scripts/check-combination.sh /tmp/blueprint-default
scripts/check-name-lengths.sh /tmp/blueprint-lengths
scripts/check-update.sh /tmp/blueprint-update
scripts/check-worktree-databases.sh /tmp/blueprint-worktrees
uvx zensical@0.1.4 build --strict
```

For the complete matrix see [working on the template](working-on-the-template.md#what-the-ci-runs).
Local runs used PostgreSQL 18 in containers and a separate Linux run with PostgreSQL 16.2
and Chromium for the cloud hook. A local smoke test started `make dev`, read `/api/healthz`
and created and listed a message through Vite. Stopping the servers left a neighboring process
alive. The Python-only image ran as UID 10001, without the development test runner or the build
certificate. Uvicorn returned HTTP 200 on `/api/healthz` with external networking disabled.
The image with the optional model endpoint rejected anonymous calls. A container using
PostgreSQL 18 started twice, loaded the packaged migration and returned the same single
seed row on both runs. An upgrade from the starting revision retained a project's custom rules, Make target
and Pyright selection. These checks cover generated projects. They cannot verify hosted
runtimes, real provider credentials, deployment permissions or product-specific behavior.

The experimental `uv audit --locked` command could not reach OSV from this environment.
As a fallback I checked the [PyPI release metadata](https://docs.pypi.org/api/json/) for
112 distinct Python package versions locked across 11 profiles. PyPI listed no active
advisories for those versions. `npm audit` reported none for the default, Railway and OIDC
frontend lockfiles. This snapshot excludes container OS packages and transient CLI installs.
Repeat the advisory scan against the release artifacts before shipping.

## Before the first real release

1. Replace example routes and fixtures. Agree on ownership, retention and deletion rules. Test
   access from a second account and decide which routes can be public.
2. Keep secrets out of previews and agent environments. Require protected checks, an independent
   review for sensitive changes and an explicit merge policy. A prompt alone cannot enforce access.
3. Rehearse a database restore and a backward-compatible migration on an isolated copy. Set
   timeouts, a pool budget and an alert on failures. Use expand, migrate, contract for breaking changes.
4. Verify an actual request through staging and confirm the deployed commit. Add a product-specific
   test for that workflow. Record which checks need live services and which ran offline.
