# Developing with coding agents

The template assumes one way of working: **you direct, the coding agent works**. Every choice in
it follows from that.

This page explains the idea to someone who has not worked this way, and shows where the template
applies each practice.

## What a coding agent is

A coding agent is an AI model that works inside your project the way a developer would. Claude
Code, Codex and Cursor are examples.

| A chat assistant | A coding agent |
| --- | --- |
| Answers with a piece of code. | Works in the project's own files. |
| You paste the code and run it. | It runs the commands and reads their output. |
| You find out whether it works. | It checks its own work, and tries again. |

An agent works in a loop until the task is done:

<div class="flow" markdown>

1. **Reads** the project's files.
2. **Edits** them.
3. **Runs** commands: the tests, the formatter, git.
4. **Reads** what they print.
5. **Repeats** until the task is done.

</div>

You describe the result you want. The agent finds the files, makes the change, checks it and
opens a pull request.

## What changes when an agent writes the code

An agent is not a faster person. It is good and bad at different things, and a project that
suits it is built around both.

| An agent… | So the project… |
| --- | --- |
| **remembers nothing between sessions.** Each task starts from zero. | keeps everything a session needs in the repository, in writing. |
| **writes and reads code very fast.** Typing is free. | prefers explicit code that is easy to check over shortcuts that save typing. |
| **can be confidently wrong.** It may say "done" when something is broken. | never takes its word: automatic checks decide whether the work is right. |
| **cannot answer a question** in the middle of a command. | has commands that never ask, and that end with a clear pass or fail. |
| **works in parallel.** Several sessions can run at once. | keeps parallel work from colliding. |

## The practices at a glance

Eleven practices follow from that table. Each has a section below.

| Practice | Where the template applies it |
| --- | --- |
| [1. Write the instructions down](#1-write-the-instructions-down-in-the-repository) | `AGENTS.md`, `.agents/skills/` |
| [2. Let checks decide](#2-let-checks-decide-not-impressions) | `make check`, the CI |
| [3. Commands that never ask](#3-commands-that-never-ask) | The `Makefile`, `copier copy --defaults` |
| [4. Code the agent can read](#4-code-the-agent-can-read-and-verify) | Plain SQL, numbered `.sql` migrations |
| [5. Small tasks](#5-small-tasks-one-pull-request-each) | One task, one branch, one pull request |
| [6. Say when the work is done](#6-say-when-the-work-is-done-before-it-starts) | "Done when", in every issue |
| [7. Match the model to the task](#7-match-the-model-to-the-task) | The level of each issue |
| [8. Agree on what the agent decides](#8-agree-on-what-the-agent-decides-alone) | "How the work flows", in `AGENTS.md` |
| [9. Keep parallel work apart](#9-keep-parallel-work-apart) | A database per worktree, a free port per test run |
| [10. Finish in production](#10-finish-in-production-not-at-the-merge) | Logfire, `look-at-production`, `obs status` |
| [11. Be careful with what you install](#11-be-careful-with-what-you-install) | The 7-day wait, pinned actions, zizmor |

## The practices, one by one

### 1. Write the instructions down, in the repository

A session remembers nothing. What you explain in a conversation is lost when it ends. So what
every session must know goes in a file the agent reads at the start.

**In the template.** Each project has an `AGENTS.md` with the layout, the commands and the
conventions. It is an open convention: Codex, Cursor and others read it directly, and Claude
Code reads it through `CLAUDE.md`.

Next to it are the *skills*: step-by-step procedures for the usual tasks, such as changing the
API or shipping a change. The project also links to the skills that FastAPI, Typer and Logfire
ship inside their packages. The agent then follows advice for the versions the project has
installed, not for the versions it remembers from training.

### 2. Let checks decide, not impressions

Give the agent a command that says, without doubt, whether the work is right. With it, the agent
tries, reads the failure, fixes and tries again, without you. Without it, you are the test.

**In the template.** `make check` runs the formatter, the linter, the type checker, the tests
against a real database, the build and the browser tests. It ends with one line per step. The CI
runs the same targets, so "it passes on my computer" and "it passes in the CI" mean the same.
[Contracts that machines check](contracts.md) explains each layer.

### 3. Commands that never ask

A command that stops to ask "Are you sure? [y/N]" blocks an agent. A command that fails and
still reports success misleads it.

**In the template.** Every `make` target runs without prompts. Each ends with a reliable *exit
code* (the number a command returns: zero for success, anything else for failure) and a summary
of what passed and failed. Generating the project needs no prompts either.

### 4. Code the agent can read and verify

Many tools exist to save people typing. They generate code out of sight, or hide a second
language behind the first. For an agent, typing costs nothing. Hidden behaviour is what costs:
the agent cannot read it, so it cannot check it.

**In the template.** Database queries are plain SQL, written next to the code that uses them.
There is no ORM (a library that writes the SQL for you from Python objects). A change to the
database is a numbered `.sql` file. What the database is asked is exactly what the file says.

### 5. Small tasks, one pull request each

A small change is easy to check and easy to undo. A large one hides mistakes, from the person
who reviews it and from the agent itself.

**In the template.** The conventions ask for one task per branch and per pull request. Each pull
request is marked to merge itself when the CI passes.

### 6. Say when the work is done before it starts

"Improve the search" has no end. "Searching for `plaza` returns the stops whose name contains
it, in alphabetical order" can be checked by a test. When whoever does the work also defines
done, done tends to mean "what I managed to build".

**In the template.** Work is written as GitHub issues with a "Done when" section: observable
behaviours, each one checkable by a test. The session that writes the issue is not the one that
implements it.

### 7. Match the model to the task

The most capable models are slower and cost more. Most tasks do not need them. A few do.

**In the template.** Each issue states a level: `light`, `standard` or `demanding`. `AGENTS.md`
maps each level to a tier of model and to how much effort it should spend. The most capable
model goes where a mistake is expensive, such as security or the data model. Lighter ones do the
rest. The same checks guard every level, and that is what makes a lighter model safe.

### 8. Agree on what the agent decides alone

An agent that asks about everything is slow. One that asks about nothing will one day delete
something that mattered.

**In the template.** `AGENTS.md` says three things. What the agent decides alone and records in
the pull request: the implementation, the names. The short list it asks first: for example, a
migration that drops data. And when it stops and reports instead of pushing through: after three
real attempts at the same failing check.
[The whole list](../guide/work-with-an-agent.md#what-the-agent-decides-and-what-it-asks) is in
the guide.

### 9. Keep parallel work apart

Agents often work on several tasks at once, each in its own *git worktree*: a second copy of the
project's files, on another branch. Two copies that share one database or one port break each
other's tests.

**In the template.** Worktrees share one local PostgreSQL, and each gets its own databases in
it. The browser tests take a free port. So two `make setup` or `make check` runs never collide.

### 10. Finish in production, not at the merge

Code that passed its tests can still fail when deployed: a missing environment variable, a
migration that did not run.

**In the template.** Logfire is the agent's window into production. The API sends a trace of
every request, and the visor sends the errors of the browser. The project declares Logfire's MCP
server, so the agent asks what is failing or slow instead of guessing, and a skill tells it what
to look for. A task ends when production confirms it. `obs status` answers the same from a
terminal.

### 11. Be careful with what you install

An agent installs packages and follows written instructions without the suspicion a person might
have. A compromised package or a malicious instruction file reaches it directly.

**In the template.** Projects only install releases that are at least 7 days old: a compromised
release is usually found and withdrawn within days. GitHub Actions are pinned to an exact
commit. zizmor audits the workflows on every check.

## What stays with you

The agent writes the code. You still:

- decide **what** the project is for,
- approve the work before it starts,
- read "Done when" to know what you will get,
- and look at the result.

The template is designed so that those are the only things that need your attention.

Ready to try it? [Work with a coding agent](../guide/work-with-an-agent.md) walks through a
first change.
