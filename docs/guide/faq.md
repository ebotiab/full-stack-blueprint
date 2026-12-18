# Common questions

Short answers to what people ask before they start. Each one links to the page with the detail.

## Before you start

### What does it cost?

The template is free and open source (MIT). Generating a project and running it on your computer
needs no account and costs nothing.

In production you pay the services you choose. The defaults let you start without paying: Render
and Neon have free plans, and every deploy target has a free or trial way to start. Limits
change, so check each service's pricing page. Your coding agent has its own price.

### What do I need to know?

How to use a terminal, and what you want to build. The agent writes the Python, the SQL and the
React.

You still direct. You read what an issue promises ("Done when"), you look at the result, and you
decide what comes next. Knowing the stack helps you judge the work, and the
[Concepts](../concepts/coding-agents.md) pages explain it from the start.

### Which coding agents work?

| Agent | What it finds in a project |
| --- | --- |
| **Claude Code** | `CLAUDE.md` (which imports `AGENTS.md`), the skills, Logfire's MCP server, and the hook that prepares a cloud session. |
| **Codex** | `AGENTS.md`, the same skills and Logfire's MCP server. A cloud environment runs the set-up script as its own first step. |
| **Cursor and others** | `AGENTS.md`, which is an open convention. |

Claude Code and Codex get the same instructions and the same skills. `make check` fails if one
of those files goes missing, or if `AGENTS.md` grows longer than Codex reads.

### Can I use it without a coding agent?

Yes. A generated project is an ordinary project. Its README covers for people what `AGENTS.md`
covers for agents, and you run the same `make` commands.

### Do I need Docker?

Only for the local database. Docker runs PostgreSQL 18 on your computer, so you install no
database yourself. A project generated with `with_database=false` needs no Docker.

### Does it work on Windows?

Yes, inside [WSL 2](https://learn.microsoft.com/windows/wsl/install) with Ubuntu. The `Makefile`
and the scripts need bash. [Step 1 of the guide](step-by-step.md#1-install-the-tools-once-per-computer)
has the details.

### How long does it take?

A few minutes on a computer that has the tools. About half an hour the first time, mostly
installing them.

## About the project you get

### What is a "visor"?

This template's name for the browser app: the part of the project people see and use. It is
optional. An API for scripts needs none.

### Is the project tied to the template?

No. Nothing in a generated project depends on the template to run. The project keeps one small
file, `.copier-answers.yml`, with your answers. It lets you
[take the template's later improvements](update.md) when you want them, and only then.

### Can I change an answer later?

Yes. Adding sign-in, email or background jobs to a project that already exists is one command.
[Update a project](update.md#change-an-answer) shows it.

### What kinds of project does it fit?

An internal tool, a SaaS, an API for scripts, a prototype, an app with an LLM assistant.
[Choosing your options](../choosing-your-options.md) has a recipe for each, and a list of what
no option covers yet (file uploads, payments, real-time updates).

### Can the visor be in my language?

Yes. Everything the visor says is in one file, `frontend/src/text.ts`: translate it. The answer
`interface_language` sets the language of the page and how dates are formatted. The code and its
documentation stay in English.

### Where is my project's own documentation?

In the project. Its `README.md` is written for people, with your project's names filled in. Its
`AGENTS.md` is written for agents. With `docs=zensical` the project also gets a documentation
site like this one.

## About working with an agent

### Can the agent spend my money or delete my data?

Not without asking. The project's `AGENTS.md` lists what an agent must ask first: a new cloud
service, anything that costs money, a migration that drops data. Nothing in the template creates
cloud resources by itself.

A session that works while you are away needs access to GitHub and nothing else: no database
password, no deploy token.
[What the agent decides, and what it asks](work-with-an-agent.md#what-the-agent-decides-and-what-it-asks)
has the full list.

### Do I have to review every pull request?

You can explicitly authorize auto-merge for a defined class of low-risk changes after required
checks pass. Otherwise the agent stops at the local diff or requested PR. For sensitive changes,
require independent review. An `approved` issue alone does not grant release permission.

### How do I know a change works in production?

The agent tells you. After a merge it looks in Logfire and says whether the new commit is live
and serving without errors. [Check that it is live](deploy.md#3-check-that-it-is-live) explains
how.

## Still stuck?

[If something fails](troubleshooting.md) lists the usual causes. The
[glossary](../concepts/glossary.md) explains the words these pages use.
