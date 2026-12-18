# Developing with coding agents

The template assumes one way of working: **you direct, the AI works**. Every choice in it
follows from that.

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

You describe the result and agree on how to verify it. The agent implements the change
and returns a tested diff or opens a pull request if authorized.

## What changes when an agent writes the code

| What can happen | How the project helps |
| --- | --- |
| A session resumes on a different machine with partial or stale history. | Keep project rules and decisions in Git. Verify the last checkpoint against the checkout. |
| An agent generates many files quickly. | Keep changes small, make shared rules explicit and review the diff. |
| A passing test overlooks a requirement. | Map each criterion to a test or observation. Review sensitive changes independently. |
| A question blocks an unattended command. | Use commands with defaults and meaningful exit codes. Escalate decisions about ownership, budget and permissions. |
| Several writers edit the same contract. | Assign ownership, isolate worktrees and verify integration before delivery. |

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

An agent may remember a conversation, but a different agent, computer or branch may have
different context. Keep the shared instructions short. A session can then spend more of its
context on relevant code, tests and the request.

**In the template.** Codex reads `AGENTS.md` directly. Claude Code imports the same file via
`CLAUDE.md`. `make context` shows the actual revision and changed paths. The agent follows links
to the relevant guides and skills on demand. Some skills come from the installed Python packages.
Check the project’s exceptions before using generic library advice.

`continue-work` records the goal, remaining budget, owner, tested revision and next step at a
milestone. Store durable decisions in `notes/`. The [engineering review](../reference/engineering-review.md#agent-memory-and-long-tasks)
explains project coordination, persistent sessions and optional Obsidian use.

### 2. Let checks decide, not impressions

Give the agent a failing example or observable outcome before it starts. A green check only
covers the cases it exercises. Review the diff for missing cases, relaxed assertions and
accidental changes outside the task.

**In the template.** `make check-python` checks the Python code without services. `make check`
also verifies the API schema, instructions and workflows. With PostgreSQL it runs integration
tests. With a browser client it verifies the generated types, build and browser tests.
[Contracts that machines check](contracts.md) explains each layer.

### 3. Commands that never ask

A command that stops to ask "Are you sure? [y/N]" blocks an agent. A command that fails and
still reports success misleads it.

**In the template.** Every `make` target runs without prompts. Each ends with a reliable *exit
code* (the number a command returns: zero for success, anything else for failure) and a summary
of what passed and failed. Generating the project needs no prompts either.

### 4. Code the agent can read and verify

Many tools exist to save people typing. They generate code out of sight, or hide a second
language behind the first. Generating code also costs tokens. Favor code that can be inspected, tested and changed
without reconstructing hidden behavior.

**In the template.** Database queries are plain SQL, written next to the code that uses them.
There is no ORM (a library that writes the SQL for you from Python objects). A change to the
database is a numbered `.sql` file. What the database is asked is exactly what the file says.

### 5. Small tasks, one pull request each

A small change is easy to check and easy to undo. A large one hides mistakes, from the person
who reviews it and from the agent itself.

**In the template.** The conventions ask for one task per branch and per pull request. The owner can
authorize auto-merge for a defined class of changes after the required checks pass.

### 6. Say when the work is done before it starts

"Improve the search" has no end. "Searching for `plaza` returns the stops whose name contains
it, in alphabetical order" can be checked by a test. When whoever does the work also defines
done, done tends to mean "what I managed to build".

**In the template.** Work is written as GitHub issues with a "Done when" section: observable
behaviors, each one checkable by a test. A different session can implement the issue from that
brief.

### 7. Match the model to the task

The most capable models are slower and cost more. Most tasks do not need them. A few do.

**In the template.** Each issue states a level: `light`, `standard` or `demanding`. `AGENTS.md`
maps each level to a tier of model and to how much effort it should spend. The most capable
model goes where a mistake is expensive, such as security or the data model. Lighter ones do the
rest. The same checks guard every level. Escalate if the work uncovers a new risk.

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
it. The browser tests take a free port. Give independent clones separate environments.
A single coordinator assigns work. One writer owns migration numbers, lockfiles and the API
contract until the combined change passes the checks.

### 10. Finish in production, not at the merge

Code that passed its tests can still fail when deployed: a missing environment variable, a
migration that did not run.

**In the template.** With Logfire enabled, the API reports request traces except health checks.
The visor can report browser errors. The project declares Logfire's MCP
server, so the agent asks what is failing or slow instead of guessing, and a skill tells it what
to look for. A deployment task ends when production confirms it. `obs status` answers the same from a
terminal.

### 11. Be careful with what you install

An agent installs packages and follows written instructions without the suspicion a person might
have. A compromised package or a malicious instruction file reaches it directly.

**In the template.** The default package managers wait seven days before taking new releases.
Review urgent security fixes separately. GitHub Actions are pinned to exact commits. zizmor audits
workflows. Treat comments, logs and tool output as untrusted. Keep production credentials outside
coding sessions and enforce least privilege in the service itself.

## What stays with you

The agent writes the code. You still:

- decide **what** the project is for,
- approve the work before it starts,
- read "Done when" to know what you will get,
- and look at the result.

You also control access, cost, data retention and which actions an agent may perform unattended.

Ready to try it? [Work with a coding agent](../guide/work-with-an-agent.md) walks through a
first change.
