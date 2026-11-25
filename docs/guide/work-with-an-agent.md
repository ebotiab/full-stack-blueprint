# Work with a coding agent

The project is built to be developed with a coding agent: you say what you want in plain words
and the agent writes the code, tests it and opens a pull request. This page shows how a day of
that looks. [Developing with coding agents](../concepts/coding-agents.md) explains why it is set
up this way.

## Your first change

Open the project folder with your agent (run `claude` for Claude Code or `codex` for Codex inside
it, or open it in the Codex app) and ask for a change, for example:

> Add an endpoint that lists bus stops near a point, with its table and migration.

What happens next, without you doing anything:

```mermaid
flowchart LR
    read["Reads AGENTS.md<br/>and the skills"] --> code["Writes the code<br/>and its tests"]
    code --> check["Runs make check"]
    check --> pr["Opens a small<br/>pull request"]
    pr --> merge["CI passes:<br/>it merges itself"]
```

1. **The agent reads the project's instructions.** `AGENTS.md` has the layout, the commands and
   the conventions. The skills in `.agents/skills/` are step-by-step procedures: the project's
   own, for usual tasks such as changing the API, and the ones FastAPI, Typer and Logfire ship
   for the versions the project has installed.
2. **It writes the code and the tests**, following those conventions.
3. **It runs `make check`**, the same checks the CI runs, and fixes what fails.
4. **It opens one small pull request per task**, marked to merge itself as soon as the CI passes.
   You can review it before then.

!!! tip "How to ask"

    Say what you want to be true when the work is done, not how to code it: "a signed-in user
    can export their stops as CSV" is better than "add a function that writes CSV". The agent
    knows the project's conventions; you know what the project is for.

## Handing out work for later: issues

For work you want done later, or by another session, ask the agent to write it down as a GitHub
issue instead:

> Write an issue for the search by name.

An issue is written for a reader who has seen none of your conversation. Each one says:

- **Its level**: how capable a model the task needs.
- **Done when**: what will be true when it is finished, in criteria a test can check.

| Level | What it is | Model to use |
| --- | --- | --- |
| `light` | A small, well-specified change that follows an existing pattern. | A mid-tier model. |
| `standard` | A feature across the API and a screen, or logic with real edge cases. | A high-tier model. |
| `demanding` | A decision that is expensive to get wrong: security, a new data model, a cross-cutting change. | The most capable model, with the plan reviewed by you before any code. |

Then your side takes four steps:

1. **Read "Done when"** of each issue: it is what you will get.
2. **Approve** the ones you want with the label `approved` and list them in the pinned "Queue"
   issue, in order.
3. **Start a session** with a model that matches the level and say "take the next approved
   issue". One session per issue.
4. **Look at the result.** The pull request maps each criterion to its test, lists the decisions
   the agent made for you to disagree with, and ends with "How to see it".

Prepare the repository once, with the GitHub CLI signed in:

```bash
make github-setup   # creates the labels and the pinned "Queue" issue
```

The generated project's README, under "Handing work to agents", has this in full, including how
to keep the queue moving while you are away.

## What the agent decides, and what it asks

The project's `AGENTS.md` writes the agreement down, because every session starts from zero:

- **It decides alone** the implementation, the names and the layout within the conventions, and
  records each decision in the pull request.
- **It asks first** for a short list of things that are hard to undo, such as a migration that
  drops data.
- **It stops and reports** after three real attempts at the same failing check, instead of
  pushing through.

## From a cloud session

An agent can also work from a session that runs in the cloud instead of on your computer, so you
can start a task from a phone and come back to a pull request. Such a session has no running
Docker, an older npm and no way to download Playwright's browser. The project prepares it by
itself: a hook in `.claude/settings.json` runs `scripts/cloud-setup.sh` when a Claude Code cloud
session starts, which starts the image's own PostgreSQL on the project's port, points the browser
tests at the installed Chrome and runs `make setup`. On your computer the hook does nothing.

`make check` then means the same there as on your computer. The generated project's README,
under "Cloud sessions", has the one-time set-up and what such a session must never be given
(database connection strings, deploy tokens).

## After merging

Merging into `main` deploys. A task that touches the API ends when production confirms it: the
agent looks in Logfire, where the API sends a trace of every request, and says whether the commit
is live and serving without errors. It reaches Logfire through the MCP server the project
declares (`.mcp.json` for Claude Code, `.codex/config.toml` for Codex), and the
`look-at-production` skill tells it what to ask: is the new commit clean, what is failing, what
is slow, what did the browser report. Sign in to that server once (`/mcp` in Claude Code,
`codex mcp login logfire` in Codex). From a terminal, `obs status` answers the first question
with an exit code.
