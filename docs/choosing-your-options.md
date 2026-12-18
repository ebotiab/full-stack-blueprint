# Choosing your options

The template asks about twenty questions, but **only seven are decisions**. The rest name things
(project, package, repository), pick a port or a region, or set a style. Their defaults are fine.

| Decision | Default | Change it when |
| --- | --- | --- |
| The visor (`with_frontend`) | Yes | Only programs call the API. |
| The database (`with_database`) | Yes | The app keeps nothing between requests. |
| Sign-in (`auth`) | None | People need accounts (`sessions`), or a customer requires SSO or MFA (`oidc`). |
| Email (`email`) | None | The app must write to people, or reset their passwords. |
| Background jobs (`jobs`) | None | Work must be retried, or runs on a schedule. |
| An LLM agent (`agent`) | None | A feature asks a model to do work. |
| Where the API runs (`api_deploy`) | Render | You want one URL on Vercel, pre-deploy steps on Railway, or FastAPI's own cloud. |

The decisions are few on purpose. Together they cover the projects a Python full-stack developer
usually builds. No answer is final: you can change each one later with `copier update` (see
[Changing your mind](#changing-your-mind)).

Three ways to decide, from fastest to most thorough: [find your project](#recipes-start-from-the-project-you-have-in-mind)
in the recipes, [answer the questions](#decide-step-by-step) of the decision tree, or read
[each decision](#the-decisions-one-by-one) in detail.

> **In a hurry?** Find your project in the recipes below, copy its flags, and add them to
> `copier copy --defaults --data project_name="…" gh:ebotiab/full-stack-blueprint my-project`.

## Recipes: start from the project you have in mind

| I'm building… | Flags | You get |
| --- | --- | --- |
| 🧪 **A prototype, a demo, a first version** | *(none: the defaults)* | Visor + API + PostgreSQL, no accounts, API on Render |
| 🔐 **An internal tool or dashboard** for a team, with login | `--data auth=sessions --data email=smtp` | Accounts with email and password, password reset by email, API keys for scripts |
| 🏢 **A SaaS for companies** that need SSO, organizations or MFA | `--data auth=oidc --data email=smtp` | Sign-in through Auth0, Keycloak, Zitadel… (the provider owns the accounts), outgoing email |
| 🗂️ **An application with several screens**: lists, forms, detail pages | `--data visor=app` (plus the sign-in flags above) | A frame with a screen per address, query hooks typed from the API schema and one cache policy, instead of a single page |
| 🤖 **An API for scripts, services or partners**, no browser UI | `--data with_frontend=false --data auth=sessions` | API only; callers use API keys you create with the CLI |
| 📊 **A public API or open data** that anyone can read | `--data with_frontend=false` | API + PostgreSQL, no accounts |
| ⏱️ **An app that imports, syncs or sends digests on a schedule** | `--data jobs=postgres` | Queued and periodic background jobs in PostgreSQL, with retries |
| 🧠 **An app with an LLM assistant or agent** | `--data agent=pydantic_ai` | One Pydantic AI agent behind `POST /api/agent`, traced in Logfire, tested offline |
| 🧮 **A tool that computes but keeps nothing** (calculator, converter, a wrapper around another API) | `--data with_database=false` | Visor + API, no database to run or pay for |
| 🌍 **A hobby or low-traffic app on a single URL** | `--data api_deploy=vercel` | Visor and API in one Vercel project (serverless) |

Recipes combine: an internal tool for scripts and people on one Vercel URL is
`--data auth=sessions --data email=smtp --data api_deploy=vercel`.

## Decide step by step

```mermaid
flowchart TD
    start([New project]) --> ui{Will people use it<br/>in a browser?}
    ui -- Yes --> fe[with_frontend: true]
    ui -- "No, only programs call it" --> nofe[with_frontend: false]
    fe --> data{Does it keep data<br/>between requests?}
    nofe --> data
    data -- Yes --> db[with_database: true]
    data -- No --> nodb[with_database: false]
    db --> who{Who signs in?}
    nodb --> who
    who -- Nobody --> none[auth: none]
    who -- "Your users: email and password,<br/>API keys (needs the database)" --> sessions[auth: sessions]
    who -- "Through an identity provider:<br/>SSO, organizations, MFA" --> oidc[auth: oidc]
    none --> mail{Does the app send email?<br/>password reset, notices}
    sessions --> mail
    oidc --> mail
    mail -- "Yes (needs the database)" --> smtp[email: smtp]
    mail -- No --> nomail[email: none]
    smtp --> later{Does work happen later<br/>or on a schedule?}
    nomail --> later
    later -- "Yes (needs the database)" --> jobs[jobs: postgres]
    later -- No --> nojobs[jobs: none]
    jobs --> llm{Does the app ask<br/>an LLM to do work?}
    nojobs --> llm
    llm -- Yes --> agent[agent: pydantic_ai]
    llm -- No --> noagent[agent: none]
    agent --> where{Where should<br/>the API run?}
    noagent --> where
    where -- "Default: Docker in the EU" --> render[api_deploy: render]
    where -- "One URL with the visor,<br/>serverless" --> vercel[api_deploy: vercel]
    where -- "Pre-deploy migrations,<br/>infrastructure as code" --> railway[api_deploy: railway]
    where -- "FastAPI's own cloud" --> fc[api_deploy: fastapi_cloud]
```

## The decisions, one by one

### 🖥️ `with_frontend`: the visor

A Vite + React + TypeScript app in `frontend/`, deployed on Vercel, that calls the API through a
client typed from its OpenAPI schema. **Default: `true`.**

| ✅ Keep it when | ❌ Turn it off when |
| --- | --- |
| People will use the project in a browser | Only programs call the API (scripts, other services, a mobile app with its own repository) |
| You want a typed client and browser tests from day one | Another team or repository owns the UI |

Without it you skip Node, npm and a Vercel project. The API is the same either way.

The visor's language is a separate, small answer: `interface_language` sets the language of the
page and how dates are written, and everything the visor says is in one file for you to
translate. [Options and defaults](reference/options.md#the-visors-language-interface_language)
has the details.

#### 🎨 `ui`: how the visor is styled (only with the visor)

| | 🌬️ `tailwind` (default) | 📄 `css` |
| --- | --- | --- |
| **What you get** | Tailwind CSS 4 through its Vite plugin; no config file | One small stylesheet, `src/index.css` |
| **How you style** | Utility classes in `className` (`flex gap-4 text-sm`), dark mode with `dark:` | CSS rules for elements and classes |
| **Best for** | Apps whose UI will grow: consistent spacing and colors, and agents write it fluently | A visor that stays one or two plain pages, or a team that prefers writing CSS |
| **Keep in mind** | One more dev dependency; long class lists if you dislike them | Grows harder to keep consistent as screens multiply |

With `tailwind`, the generated pages keep their markup and get their look from a few base rules
in `src/index.css`. New components use utility classes. Ready components (shadcn/ui) come later,
from its CLI, if the project wants them.

#### 🧭 `visor`: one page or several screens (only with the visor)

| | 📄 `page` (default) | 🗂️ `app` |
| --- | --- | --- |
| **What you get** | One page: the example in a single component, with no library beyond React | A frame with screens at their own addresses (React Router), query hooks typed from the API schema (TanStack Query), one cache policy, and the example as a list with a form and a detail screen |
| **How a screen gets its data** | A `fetch` in a `useEffect`, through the typed client | `$api.useQuery` and `$api.useMutation`: typed from the same schema, cached, and refreshed after every change |
| **Best for** | A dashboard, a status page, one form: anything that stays on one screen | An application: several screens, forms, and data that more than one of them shows |
| **Keep in mind** | The second screen means adding a router and a query library yourself | Three more dependencies, and two more routes in the example API |

Choose `app` when you already know the project has more than one screen. Switching later is
`copier update --defaults --data visor=app`: clean while the project still has the example
screen, and a merge by hand once you have replaced it.
[Options and defaults](reference/options.md#what-visor-app-adds) lists each piece.

### 🐘 `with_database`: PostgreSQL

PostgreSQL 18 in Docker on your computer and Neon in production, with asyncpg, plain SQL and
numbered migrations. **Default: `true`.**

| ✅ Keep it when | ❌ Turn it off when |
| --- | --- |
| Anything must survive a restart: users, records, settings, history | The API only computes, converts or calls other APIs |
| You may add accounts or email later (both need it) | You want the lightest possible project and will never store data |

Without it there is no Docker, no Neon and no migrations, but also no `auth=sessions` and no
`email=smtp`.

### 🔐 `auth`: who can sign in

| | 🚫 `none` (default) | 🔑 `sessions` | 🏢 `oidc` |
| --- | --- | --- | --- |
| **Who owns the accounts** | Nobody: everything is public | Your database | An identity provider (Auth0, Keycloak, Zitadel, Logto, Neon Auth, Clerk…) |
| **How people sign in** | Nothing to do | Email and password in the visor; API keys for scripts | At the provider's page (SSO, social login, MFA, passkeys: whatever it offers) |
| **Best for** | Public sites and APIs, prototypes | Internal tools, apps for a known group, APIs for scripts | B2B SaaS, companies that require SSO or SAML, apps that need MFA |
| **What you set up** | Nothing | The first admin, with one CLI command | An application at the provider, its issuer URL and the API audience (or allowed frontend origins for a dedicated Clerk instance) |
| **Monthly cost** | None | None | The provider's plan (most have a free tier) |
| **Needs the database** | No | Yes | No (with one, users get a row) |
| **Personal data** | — | Stays in your PostgreSQL | Also at the provider |

Rule of thumb: **start with `sessions`** unless a customer requires SSO or MFA. It has no
external service and no monthly bill, and the session lives in a cookie that page scripts cannot
read. With `oidc` the visor holds the provider's token in the browser.

Both protect routes the same way (`user: CurrentUser`). So switching later changes the sign-in
screen and the settings, not your routes. A database with existing accounts also needs the
[account migration](#switching-sign-in-modes-with-existing-accounts).

> **Note.** There is no public sign-up page: with `sessions` you create accounts with the CLI
> (`users create`). Opening registration is a small change an agent can make when you need it.

### ✉️ `email`: outgoing email

SMTP, so any transactional provider works (Resend, Postmark, Amazon SES, Brevo…). Locally,
Mailpit catches every message and shows it at http://localhost:8025. **Default: `none`.**

| ✅ Choose `smtp` when | ❌ Leave `none` when |
| --- | --- |
| You use `auth=sessions`: it adds password reset with one-time codes | Nobody needs to hear from the app |
| The app must notify people: invitations, receipts, alerts | You only send newsletters: use your provider's marketing tool instead |

It needs the database (Mailpit runs in its docker-compose) and a provider account to deploy.

### ⏱️ `jobs`: background jobs

Jobs and periodic tasks kept in PostgreSQL, run by the API process itself, by a dedicated worker,
or by a scheduled call. No Redis, no queue service. **Default: `none`.**

| ✅ Choose `postgres` when | ❌ Leave `none` when |
| --- | --- |
| Work can fail and must be retried: webhooks, emails, calls to other APIs | Everything finishes within the request |
| Something runs on a schedule: imports, syncs, digests, cleanups | Short best-effort work after the response is enough (FastAPI's `BackgroundTasks`) |
| A request starts work that takes longer than a page should wait | Jobs last hours: use a dedicated worker or queue service from the start |

The Railway profile uses the API process. Choose an always-on service for periodic work.
Free services can sleep, and polling can consume the allowance. On Render, FastAPI Cloud and
Vercel the generated GitHub Actions schedule requests a tick every 10 minutes. GitHub may delay
or skip a run. Check included minutes and compute costs before enabling it. For strict timing
use a dedicated worker and monitor its progress. All profiles need PostgreSQL for these jobs.

### 🧠 `agent`: an LLM agent

One agent built with Pydantic AI behind `POST /api/agent`, with an example tool, usage limits,
Logfire traces and offline tests, so the agent code starts from a working base. **Default: `none`.**

| ✅ Choose `pydantic_ai` when | ❌ Leave `none` when |
| --- | --- |
| The app asks a model to answer, classify, extract or act with tools | No feature calls a model |
| You want agent runs traced and tested from the first commit | You will call a model from a script outside the API |

It needs a model provider's key in production: `ANTHROPIC_API_KEY` for the default model.
Without a key it answers 503. With `auth=none`, enabling anonymous access also requires
`<PREFIX>AGENT_ALLOW_PUBLIC=true`. Set rate and spending limits first. AI trace content is off
by default. Leave `agent=none` for a project that only uses AI to write its code.

### 🚀 `api_deploy`: where the API runs

The visor always goes on Vercel and proxies `/api`, so the browser sees a single domain.

| | 🟣 `render` (default) | ▲ `vercel` | 🚂 `railway` | ⚡ `fastapi_cloud` |
| --- | --- | --- | --- | --- |
| **How it runs** | A Docker container that sleeps on the free plan | Python functions next to the visor, one project and one URL | A Docker container | FastAPI's own platform, deployed from GitHub Actions |
| **Region** | Frankfurt | Frankfurt (`fra1`) | Amsterdam | Confirm region availability for the app |
| **Migrations** | At start-up | In a deploy workflow, before the code goes live | Pre-deploy command | At start-up |
| **Best for** | Most projects: simple, EU, free plan to start | Hobby and low-traffic apps; one URL for everything | Teams that want infrastructure as code and pre-deploy steps | Managed Python builds and automatic scale-to-zero |
| **Keep in mind** | Free plan: the first request after 15 idle minutes takes about a minute | Cold starts; long jobs and WebSockets do not fit functions | Free services can sleep. Always-on workloads need a suitable plan. | Confirm rollback availability before relying on it. |

Review the provider terms for your workload. [Render Free](https://render.com/docs/free)
sleeps after inactivity. [Railway Free](https://railway.com/pricing) has usage limits.
[Vercel Hobby](https://vercel.com/docs/plans/hobby) is for personal, non-commercial work.
[FastAPI Cloud](https://fastapicloud.com/pricing/) has a Hobby plan and usage charges on Pro.
Only your selected API target's deploy files are generated.

### 🔭 `logfire_region`: where your Logfire account lives

`eu` (default) or `us`. Logfire is how the coding agent sees production, and the project declares
Logfire's MCP server for the region you choose. An account stays in the region where it signed
up, so answer with the one you have. A new account can pick either.

### 🧰 `type_checker`: leave the default

VS Code uses the backend's locked ty for navigation, completions and diagnostics in both profiles.
Choose which checker must pass in `make check` and the Backend CI check:

| Answer | Required check | Additional feedback on pull requests |
| --- | --- | --- |
| `ty` (new projects) | ty on the backend sources and tests | The required check reports the editor's diagnostics. |
| `pyright` | Pyright in standard mode on the same files | The `ty (informational)` job annotates the diff. |

`copier update --defaults` preserves a saved `type_checker: pyright`, including in the example.
To choose that profile explicitly, pass `--data type_checker=pyright` when copying or updating.

## Combinations that do not exist

| Combination | Why |
| --- | --- |
| `auth=sessions` without a database | Accounts and sessions live in PostgreSQL |
| `email=smtp` without a database | Mailpit runs in the database's docker-compose |
| `jobs=postgres` without a database | The jobs live in a PostgreSQL table |

Copier refuses them with a message that says what to change.

## What no option covers (yet)

These needs come up often, but they depend too much on the project to be a question. Ask your
agent for each one, in its own pull request. The project's `AGENTS.md` keeps the change in the
template's style.

| Need | A good start |
| --- | --- |
| File uploads | Object storage (Vercel Blob, Cloudflare R2, S3) with presigned URLs; keep only the key in PostgreSQL |
| Payments | Stripe Checkout and a webhook route that verifies the signature |
| A chat screen and conversation history for the agent | Pydantic AI's adapter for the AI SDK's `useChat` in the visor; a table of messages |
| Real-time updates | Server-sent events from FastAPI (not on `vercel`, whose functions end with the request) |

## Documentation

`docs=markdown`, the default, keeps the README as the project's documentation: nothing to build
and nothing to host.

Choose `--data docs=zensical` when people other than its developers will read about the project:
users of a public API, a team that operates it, an open-source audience. It adds a documentation
site in `docs/`, built by [Zensical](https://zensical.org), checked by `make check` and published
to GitHub Pages.

Skip it for a prototype or an internal tool with a handful of users. Adding it later is one
`copier update`.

## Commit style

`commit_style=gitmoji`, the default, starts commit subjects, PR titles and squash subjects with
one emoji: `🐛 Reject expired sessions`. Keep it for a small visual cue when you review an
agent's work.

Choose `--data commit_style=plain` for messages without emojis: for accessibility preferences,
or for tools that handle Unicode poorly. Neither style automates versions or changelogs.
[Commit style](commit-style.md) shows both and explains the tradeoffs.

## Changing your mind

Every decision can be changed in an existing project, with a clean worktree:

```bash
copier update --defaults --data auth=sessions --data email=smtp --data jobs=postgres
make setup && make check
```

What happens:

| You | Copier | You then |
| --- | --- | --- |
| Turn an option **on** | Adds its files, and applies the changes to files you have edited too. It leaves conflict markers where both changed the same lines. | Resolve any conflict, and run `make setup && make check`. |
| Turn an option **off** | Takes its files out. It does not drop the tables its migrations created. | Drop those tables with a new migration if you want them gone. Check that nothing of yours still imports the removed code. |

A question your project never answered takes the current default on update. Two cases to know:

- A visor generated before `ui` existed (before v0.7.0) becomes Tailwind. Add `--data ui=css` to
  keep its stylesheet.
- A project without `commit_style` takes `gitmoji`. Add `--data commit_style=plain` to keep its
  plain messages.

`--data commit_style=plain` also switches a Gitmoji project to plain, and
`--data commit_style=gitmoji` switches back. Copier saves the answer for future updates. Only
future messages change: do not rewrite past commits.

### Switching sign-in modes with existing accounts

Both `sessions` and database-backed `oidc` create a table called `users`, with different
columns. Once a database has run either sign-in migration, switching to the other mode needs
a project-specific migration. This also applies if sign-in was turned off in between.

1. Back up the database and rehearse on a restored copy. Inventory references to `users.id`,
   account status, administrative privileges and active credentials.
2. Run Copier on a branch. Restore every previously applied SQL file from Git with its original
   contents, including optional password-reset migrations. Remove the newly generated,
   still-unapplied sign-in bootstrap file that also creates `users`.
3. Write a new numbered migration that converts the existing rows in place and preserves their
   IDs and foreign keys. For OIDC, establish a verified, unique mapping from each account to
   its provider issuer and subject. Email alone is insufficient. For sessions, establish unique
   verified addresses, a secure first-password enrollment and an explicit access policy for
   accounts awaiting enrollment. Review how the new mode enforces disabled accounts and roles.
4. Coordinate the cutover with authentication and application writes. Revoke obsolete
   credentials and verify account ownership, privileges, foreign keys and sign-in against the
   restored data. Run the full migration sequence on an empty database too. Keep the backup
   and previous application version for rollback.
