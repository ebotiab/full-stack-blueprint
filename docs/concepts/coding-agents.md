# Developing with coding agents

This template assumes a particular way of working: **you direct the work and a coding agent
writes most of the code**. Every choice in it follows from that. This page explains the idea for
someone who has not worked this way before, and the practices the template builds in.

## What a coding agent is

A coding agent is an AI model that works inside your project the way a developer would. Claude
Code, Codex and Cursor are examples. Unlike a chat assistant that answers with a piece of code for
you to paste, an agent:

- **reads** the files of the project,
- **edits** them,
- **runs commands** (the tests, the formatter, git) and reads their output,
- and **repeats** until the task is done.

You describe the result you want. The agent finds the files, makes the change, checks it and
opens a pull request.

## What changes when an agent writes the code

An agent is not a faster person. It is good and bad at different things, and a project that suits
it is built around both.

| An agent… | So the project… |
| --- | --- |
| **remembers nothing between sessions.** Each task starts from zero: it has not seen yesterday's conversation. | keeps everything a session needs in the repository, in writing. |
| **writes and reads code very fast.** Typing is free. | prefers explicit code that is easy to read and check over shortcuts that save typing. |
| **can be confidently wrong.** It may say "done" when something is broken. | never takes its word: automatic checks decide whether the work is right. |
| **cannot answer a prompt halfway through a command**, or does so badly. | has commands that never ask anything and end with a clear pass or fail. |
| **works in parallel.** Several sessions can run at once. | keeps parallel work from colliding. |

## The practices, and where the template applies them

### 1. Write the instructions down, in the repository

Because a session remembers nothing, anything you explain in a conversation is lost when it ends.
What every session must know belongs in a file the agent reads at the start.

**In the template:** each project has an `AGENTS.md` with the layout, the commands and the
conventions. It is an open convention that Codex, Cursor and others read directly; Claude Code
reads it through `CLAUDE.md`. Next to it, *skills* are step-by-step procedures for usual tasks,
such as changing the API or shipping a change. The project also links to the skills that FastAPI,
Typer and Logfire ship inside their packages, so the agent follows advice for the versions the
project has installed, not for the versions it remembers from training.

### 2. Let checks decide, not impressions

The most useful thing you can give an agent is a command that says, without any doubt, whether
the work is right. With it the agent can try, read the failure, fix and try again, without you.
Without it, you are the test.

**In the template:** `make check` runs the formatter, the linter, the type checker, the tests
against a real database, the build and the browser tests, and ends with one line per step. The CI
runs the same targets, so "it passes on my machine" and "it passes in the CI" mean the same.
[Contracts that machines check](contracts.md) explains each layer.

### 3. Commands that never ask

A command that stops to ask "Are you sure? [y/N]" blocks an agent, and one that fails but still
reports success misleads it.

**In the template:** every `make` target runs without prompts and ends with a reliable exit code
(the number a command returns: zero for success, anything else for failure) and a summary of what
passed and failed. Generating the project needs no prompts either.

### 4. Code the agent can read and verify

Many tools exist to save people typing: they generate code out of sight or hide a second language
behind the first. For an agent typing costs nothing, while hidden behaviour is something it
cannot read, and therefore cannot check.

**In the template:** database queries are plain SQL, written next to the code that uses them,
with no ORM (a library that writes the SQL for you from Python objects). A change to the database
is a numbered `.sql` file. What the database will be asked to do is exactly what the file says.

### 5. Small tasks, one pull request each

A small change is easy to check and easy to undo. A large one hides mistakes, for a person
reviewing it and for the agent itself.

**In the template:** the conventions ask for one task per branch and per pull request, marked to
merge itself when the CI passes.

### 6. Say when the work is done before it starts

"Improve the search" has no end. "Searching for `plaza` returns the stops whose name contains it,
in alphabetical order" can be checked by a test. If done is defined by whoever does the work, it
tends to mean "what I managed to build".

**In the template:** work is written as GitHub issues with a "Done when" section: observable
behaviours, each checkable by a test. The session that writes the issue is not the one that
implements it.

### 7. Match the model to the task

The most capable models are slower and cost more. Most tasks do not need them, and a few do.

**In the template:** each issue states a level, `light`, `standard` or `demanding`, that
`AGENTS.md` maps to a tier of model and how much effort it should spend. The most capable model
goes where a mistake is expensive, such as security or the data model; lighter ones do the rest.
The same checks guard every level, which is what makes a lighter model safe to use.

### 8. Agree on what the agent decides alone

An agent that asks about everything is slow, and one that asks about nothing will one day delete
something that mattered.

**In the template:** `AGENTS.md` says what the agent decides alone and records in the pull
request (the implementation, the names), the short list it asks first (for example, a migration
that drops data), and when it stops and reports instead of pushing through: after three real
attempts at the same failing check.

### 9. Keep parallel work apart

Agents often work on several tasks at once, each in its own *git worktree*: a second copy of the
project's files on another branch. Two copies that share one database or one port break each
other's tests.

**In the template:** worktrees share one local PostgreSQL but each gets its own databases, and
the browser tests take a free port, so their `make setup` and `make check` runs never collide.

### 10. Finish in production, not at the merge

Code that passed its tests can still fail when deployed: a missing environment variable, a
migration that did not run.

**In the template:** Logfire is the agent's window into production. The API sends a trace of
every request and the visor the errors of the browser; the project declares Logfire's MCP server,
so the agent can ask what is failing or slow instead of guessing, and a skill tells it what to
look for. A task ends when production confirms it; `obs status` answers that from a terminal.

### 11. Be careful with what you install

An agent installs packages and follows written instructions without the suspicion a person might
have. A compromised package or a malicious instruction file reaches it directly.

**In the template:** projects only install releases that are at least 7 days old, because a
compromised release is usually found and withdrawn within days. GitHub Actions are pinned to an
exact commit, and the workflows are audited by zizmor on every check.

## What stays with you

The agent writes the code. You still decide **what** the project is for, approve the work before
it starts, read "Done when" to know what you will get, and look at the result. The template is
designed so that those are the only things that need your attention.

Ready to try it? [Work with a coding agent](../guide/work-with-an-agent.md) walks through a first
change.
