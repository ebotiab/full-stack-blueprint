# Glossary

The words these pages use, in plain terms.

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

**Branch**
:   A separate line of work in git. A change is made on a branch and joins `main` through a pull
    request.

**CI (continuous integration)**
:   A service that runs the project's checks automatically on every pull request. Here, GitHub
    Actions.

**Cloud session**
:   A session of a coding agent that runs on a machine in the cloud instead of on your computer,
    so you can start a task from a phone and come back to a pull request. The project prepares
    such a machine by itself (`scripts/cloud-setup.sh`).

**CLI (command-line interface)**
:   A program you use by typing commands in a terminal.

**Container**
:   An isolated box in which Docker runs a program, with everything it needs inside. Here it
    runs the local PostgreSQL.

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

**Linter**
:   A tool that reads code and points at likely mistakes. Here: ruff and oxlint.

**Lockfile**
:   A file with the exact version of every installed package (`uv.lock`, `package-lock.json`), so
    that every machine installs the same.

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

**Repository**
:   A project's files and their full history, kept by git. GitHub hosts a copy online.

**Skill**
:   A written, step-by-step procedure that a coding agent follows for a kind of task, kept in
    `.agents/skills/`.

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
