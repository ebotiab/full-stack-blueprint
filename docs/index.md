---
hide:
  - navigation
---

<div class="hero" markdown>

# full-stack-blueprint

<p class="tagline">A Python + React web project, generated in minutes.
You direct, the AI works.</p>

[Quick start](guide/quick-start.md){ .md-button .md-button--primary }
[Step-by-step guide](guide/step-by-step.md){ .md-button }

</div>

full-stack-blueprint is a **template**. Answer a few questions and it writes a complete web
project into a folder of your own: an API, a browser app, a database, the tests and the deploy
configuration. From then on the project is yours.

It is built for one way of working: **you direct, the AI works**. You say what you
want. An agent such as Claude Code or Codex writes the code, checks it and ships it.

## From nothing to production

Four steps, each with its own page.

<div class="grid cards" markdown>

- :lucide-file-plus: **1. Generate**

    Answer the template's questions. You get a project in its own folder, in a few minutes.

    [Create your project](guide/step-by-step.md)

- :lucide-play: **2. Run**

    `make setup` installs everything. `make dev` runs the API and the browser app on your
    computer.

    [Quick start](guide/quick-start.md)

- :lucide-bot: **3. Build**

    Ask the agent for a change. It writes the code and the tests, and opens a pull request.

    [Work with a coding agent](guide/work-with-an-agent.md)

- :lucide-rocket: **4. Deploy**

    Connect the services once. After that, merging into `main` deploys.

    [Deploy](guide/deploy.md)

</div>

You need no cloud account until step 4.

## What you get

<div class="grid cards" markdown>

- :lucide-server: **An API**

    FastAPI on Python 3.15, plain SQL with asyncpg, SQL migrations and a small command-line tool.

- :lucide-monitor: **A visor** *(optional)*

    The browser app: React 19, Vite and TypeScript, with a client typed from the API.

- :lucide-database: **A database** *(optional)*

    PostgreSQL 18 in Docker on your computer, Neon in production.

- :lucide-circle-check: **Checks**

    Format, lint, types, tests against a real database and browser tests. One command runs them
    all: `make check`.

- :lucide-rocket: **Deploy**

    Render (default), FastAPI Cloud, Railway or Vercel for the API. Vercel for the visor.

- :lucide-bot: **Instructions for agents**

    An `AGENTS.md`, skills and commands that never ask. Claude Code and Codex find the same
    instructions; Cursor and others read `AGENTS.md` too.

</div>

A new project starts small on purpose: one page that lists messages from the database, with the
API route, the migration and the tests behind it. You replace the example with your own work.

<figure markdown>
  ![The visor of a new project: the project's name and one message from the database](assets/visor-light.png#only-light){ .screenshot width="640" }
  ![The visor of a new project: the project's name and one message from the database](assets/visor-dark.png#only-dark){ .screenshot width="640" }
  <figcaption>The visor of a new project, right after <code>make dev</code>.</figcaption>
</figure>

!!! tip "See a whole project before you start"

    [full-stack-blueprint-example](https://github.com/ebotiab/full-stack-blueprint-example) is a
    project generated from this template and updated at every release. Browse its code, its
    README and its passing CI. It also turns on sign-in, the LLM agent and the documentation
    site, so it shows more than a default project has, and it adds a public demo of its own (a
    chat and a visitor account), which a new project does not get.

## How it fits together

**What runs.** The browser loads the visor. The visor calls the API under `/api`. The API asks
PostgreSQL. Both report to Logfire, where the agent looks when it needs to know what production
is doing.

```mermaid
flowchart TD
    browser(["Browser"])
    subgraph project["Your project"]
        visor["Visor<br/>React · Vite · TypeScript"]
        api["API<br/>FastAPI · asyncpg"]
        db[("PostgreSQL")]
    end
    logfire["Logfire<br/>traces and errors"]
    agent(["Coding agent"])
    browser --> visor
    visor -- "/api, typed client" --> api
    api -- "plain SQL" --> db
    visor -. "browser errors" .-> logfire
    api -. "a trace of every request" .-> logfire
    agent -. "asks, through its MCP server" .-> logfire
```

**How a change reaches production.** Grant publication and release permissions separately.

<div class="flow" markdown>

1. **You ask** for a change.
2. **The agent** writes the code and its tests, and runs `make check`.
3. **A pull request** opens. The CI runs the same checks.
4. **You authorize a merge** into `main`, which deploys the change.
5. **The agent confirms** in Logfire that the commit is live and clean.

</div>

## Where to go next

<div class="grid cards" markdown>

- **I want a project now**

    [Quick start](guide/quick-start.md) if your computer already has the tools.
    The [step-by-step guide](guide/step-by-step.md) if it does not.

- **I have questions first**

    [Common questions](guide/faq.md): what it costs, what you need to know, which agents work.

- **I want to understand the choices**

    [Developing with coding agents](concepts/coding-agents.md) explains the way of working.
    [Why these tools](concepts/why-these-tools.md) says what each tool is for.

- **I am deciding my answers**

    [Choosing your options](choosing-your-options.md) has recipes by kind of project and a
    decision tree.

- **I found a word I do not know**

    The [glossary](concepts/glossary.md) explains the terms these pages use.

- **Something failed**

    [If something fails](guide/troubleshooting.md) lists the usual causes and their fixes.

</div>
