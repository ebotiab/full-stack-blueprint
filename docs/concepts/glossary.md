# Glossary

The words these pages use, in plain terms, from A to Z.

**Agent (coding agent)**
:   An AI model that works inside a project: it reads files, edits them and runs commands until a
    task is done. Claude Code, Codex and Cursor are examples.
    See [Developing with coding agents](coding-agents.md).

**`AGENTS.md`**
:   A file at the root of a project with the instructions for coding agents: the layout, the
    commands and the conventions.

**API**
:   The part of the project that runs on a server and answers requests with data. The visor, or
    any other program, talks to it.

**Async (asynchronous)**
:   A way for the server to answer another request while the first waits for something, such as
    a reply from the database. See [Why the project uses async](why-async.md).

**Auto-merge**
:   A mark on a pull request that tells GitHub to merge it as soon as its checks pass, and never
    if they fail.

**Branch**
:   A separate line of work in git. A change is made on a branch and joins `main` through a pull
    request.

**CI (continuous integration)**
:   A service that runs the project's checks automatically on every pull request. Here, GitHub
    Actions.

**CLI (command-line interface)**
:   A program you use by typing commands in a terminal.

**Cloud session**
:   A session of a coding agent that runs on a machine in the cloud instead of on your computer,
    so you can start a task from a phone and come back to a pull request. The project prepares
    such a machine by itself (`scripts/cloud-setup.sh`).

**Container**
:   An isolated box in which Docker runs a program, with everything it needs inside. Here it
    runs the local PostgreSQL.

**Copier**
:   The tool that generates a project from this template, and later updates it when the
    template improves. See [Update a project](../guide/update.md).

**Deploy**
:   To put a version of the project on the servers where its users reach it.

**Environment variable**
:   A named value given to a program from outside its code, used for configuration and secrets
    such as `DATABASE_URL`.

**Exit code**
:   The number a command returns when it ends: zero for success, anything else for failure. It is
    how a script or an agent knows whether a command worked.

**Formatter**
:   A tool that rewrites code in one consistent style. Here: ruff and oxfmt.

**Function (serverless)**
:   A way to run an API without a server that stays on: the platform starts the code for each
    request and stops it afterwards. The `vercel` target runs the API this way.

**Hook**
:   A command that a tool runs by itself at a given moment. Here, the one that prepares a cloud
    session when it starts.

**Issue**
:   A task written down on GitHub. Here an issue says how capable a model it needs (its level)
    and when it is done. See [Work with a coding agent](../guide/work-with-an-agent.md).

**Level**
:   How capable a model an issue needs: `light`, `standard` or `demanding`.

**Linter**
:   A tool that reads code and points at likely mistakes. Here: ruff and oxlint.

**Lockfile**
:   A file with the exact version of every installed package (`uv.lock`, `package-lock.json`), so
    that every machine installs the same.

**Logfire**
:   The service that records what the deployed project does. It is how you and the agent see
    production.

**Make (`make`, `Makefile`)**
:   A tool that gives each task of the project one short command, such as `make check`. The
    `Makefile` is the file that lists them.

**MCP server**
:   A service an agent can call as a tool, through the Model Context Protocol. The project
    declares Logfire's, so the agent can query what production is doing instead of guessing.

**Migration**
:   A change to the structure of the database, such as a new table or column. Here, a numbered
    `.sql` file.

**OIDC (OpenID Connect)**
:   A standard for signing in through an external identity provider, such as Auth0 or Keycloak.

**OpenAPI**
:   A standard format that describes an API: its routes, what each takes and returns.
    See [Contracts that machines check](contracts.md).

**ORM (object-relational mapper)**
:   A library that writes SQL for you from objects in your programming language. This template
    does not use one.

**Pull request (PR)**
:   A proposal to merge a branch into `main` on GitHub. The CI runs on it, and it can be reviewed
    before it merges.

**Queue**
:   The pinned GitHub issue that lists the approved issues in the order to take them.

**Repository**
:   A project's files and their full history, kept by git. GitHub hosts a copy online.

**Secret (token, key)**
:   A value that proves who is asking, such as a password. It is given to a program through an
    environment variable and never written in the repository.

**Session**
:   One conversation with a coding agent, from the first message to the last. A new session
    remembers nothing of earlier ones.

**Skill**
:   A written, step-by-step procedure that a coding agent follows for a kind of task, kept in
    `.agents/skills/`.

**Slug**
:   The project's short name, in lowercase with hyphens, such as `bus-stops`. It names the
    repository, the command-line tool and the services.

**SQL**
:   The language for asking a database for data and changing it.

**Template**
:   A project with blanks. Copier fills the blanks with your answers and writes a new project.

**Trace**
:   The record of what happened during one request: which code ran, which queries, how long each
    took and any error. Logfire collects them.

**Type checker**
:   A tool that reads code without running it and reports where values of the wrong kind are
    used. Here: pyright or ty for Python, the TypeScript compiler for the visor.

**Visor**
:   This template's name for the browser app: the part of the project people see and use.

**Worktree**
:   A second copy of a repository's files, on another branch, so that two tasks can be worked on
    at the same time.
