---
hide:
  - navigation
---

<div class="hero" markdown>

# full-stack-blueprint

<p class="tagline">A Python + React web project, ready in minutes and built for coding agents:
FastAPI, PostgreSQL, React and TypeScript, with tests, CI and deploy configuration included.</p>

[Quick start](guide/quick-start.md){ .md-button .md-button--primary }
[Step-by-step guide](guide/step-by-step.md){ .md-button }

</div>

full-stack-blueprint is a **template**: you answer a few questions and it generates a complete
web project in a folder of your own. From then on the project is yours. You direct the work and a
coding agent, such as Claude Code, writes most of the code.

## What you get

<div class="grid cards" markdown>

- :lucide-server: **An API**

    FastAPI on Python 3.14, plain SQL with asyncpg, SQL migrations and a small command-line tool.

- :lucide-monitor: **A visor** *(optional)*

    The browser app: React 19, Vite and TypeScript, with a client typed from the API.

- :lucide-database: **A database** *(optional)*

    PostgreSQL 18 in Docker on your machine, Neon in production.

- :lucide-circle-check: **Checks**

    Format, lint, types, tests against a real database and browser tests, all in one
    `make check`.

- :lucide-rocket: **Deploy**

    Render (default), FastAPI Cloud, Railway or Vercel for the API; Vercel for the visor.

- :lucide-bot: **Instructions for agents**

    An `AGENTS.md`, skills and commands that never ask, for Claude Code, Codex, Cursor and others.

</div>

!!! tip "See the result before you start"

    [full-stack-blueprint-example](https://github.com/ebotiab/full-stack-blueprint-example) is a
    project generated from this template and updated at every release. Browse its code, its
    README and its passing CI to see exactly what you will get.

## How it fits together

What runs:

```mermaid
flowchart LR
    browser(["Browser"])
    subgraph project["Your project"]
        visor["Visor<br/>React · Vite · TypeScript"]
        api["API<br/>FastAPI · asyncpg"]
        db[("PostgreSQL")]
    end
    logfire["Logfire<br/>traces and errors"]
    browser --> visor
    visor -- "/api, typed client" --> api
    api -- "plain SQL" --> db
    visor -.-> logfire
    api -.-> logfire
```

How a change reaches production:

```mermaid
flowchart LR
    ask["You ask<br/>for a change"] --> agent["The agent writes code<br/>and tests, then runs<br/>make check"]
    agent --> pr["Pull request:<br/>CI runs the<br/>same checks"]
    pr --> deploy["Auto-merge<br/>into main,<br/>then deploy"]
    deploy --> obs["obs status<br/>confirms it<br/>in Logfire"]
```

## Where to go next

<div class="grid cards" markdown>

- **I want a project now**

    [Quick start](guide/quick-start.md) if your computer already has the tools;
    the [step-by-step guide](guide/step-by-step.md) if it does not.

- **I want to understand the choices**

    [Developing with coding agents](concepts/coding-agents.md) explains the way of working, and
    [Why these tools](concepts/why-these-tools.md) what each tool is for.

- **I am deciding my answers**

    [Choosing your options](choosing-your-options.md) has recipes by kind of project and a
    decision tree.

- **A word I do not know**

    The [glossary](concepts/glossary.md) explains the terms these pages use.

</div>
