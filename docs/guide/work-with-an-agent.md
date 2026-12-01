# Work with a coding agent

You direct, the coding agent works. You say what you want in plain words. The agent writes the
code, tests it and opens a pull request.

This page shows what a day of that looks like.
[Developing with coding agents](../concepts/coding-agents.md) explains why the project is set up
this way.

## Your first change

Open the project's folder with your agent: run `claude` (Claude Code) or `codex` (Codex) inside
it, or open the folder in the agent's app. Then ask for a change:

> Add an endpoint that lists bus stops near a point, with its table and migration.

What happens next, without you:

<div class="flow" markdown>

1. **Reads** the project's instructions.
2. **Writes** the code and its tests.
3. **Runs** the checks.
4. **Opens** a pull request.
5. **Merges** when the CI passes.
6. **Confirms** it in production.

</div>

1. **It reads the project's instructions.** `AGENTS.md` has the layout, the commands and the
   conventions. The skills are step-by-step procedures for the usual tasks.
2. **It writes the code and the tests**, following those conventions.
3. **It runs `make check`**, the same checks the CI runs, and fixes what fails.
4. **It opens one small pull request per task**, marked to merge itself when the CI passes. You
   can review it before then.
5. **The pull request merges**, and merging into `main` deploys.
6. **It looks at production** when the change touched the API, and tells you whether the new
   commit is live and serving without errors. [After merging](#after-merging) has the details.

!!! tip "How to ask"

    Say what you want to be true when the work is done, not how to code it. "A signed-in user
    can export their stops as CSV" is better than "add a function that writes CSV". The agent
    knows the project's conventions. You know what the project is for.

### What you get back

Every pull request has the same five parts, so you always know where to look:

| Part | What it tells you |
| --- | --- |
| **What changes and why** | The change in a few lines, and the issue it closes. |
| **Done when** | Each criterion, next to the test that checks it. |
| **Decisions made** | The choices you might have made differently, each with its reason. Disagree here. |
| **Review** | What deserves your attention, and which checks passed. |
| **How to see it** | The screen and the steps: where to go, what to do, what appears. |

## What the agent reads

Claude Code and Codex find the same instructions and skills in a project. `make check` fails if
`AGENTS.md`, the import in `CLAUDE.md` or the link to the skills goes missing, or if `AGENTS.md`
grows longer than Codex reads.

| | Claude Code | Codex |
| --- | --- | --- |
| **Instructions** | `CLAUDE.md`, which imports `AGENTS.md` | `AGENTS.md` |
| **Skills** | `.claude/skills/`, a link to `.agents/skills/` | `.agents/skills/` |
| **Logfire's MCP server** | `.mcp.json` | `.codex/config.toml` |
| **Sign in to Logfire, once** | `/mcp` | `codex mcp login logfire` |
| **A cloud session's set-up** | a hook in `.claude/settings.json` | the environment's set-up step: `bash scripts/cloud-setup.sh --force` |

Cursor and other agents read `AGENTS.md` too: it is an open convention.

Codex reads the first 32 KiB of `AGENTS.md` unless a setting says otherwise, and cuts a longer
file there. With many options on, a project's `AGENTS.md` is longer than that. So the project's
`.codex/config.toml` raises the limit to 64 KiB (`project_doc_max_bytes`), and `make check` fails
if the file grows past it. Codex applies that file only in a project you trust: say yes when it
asks.

The skills a project starts with:

| Skill | The agent uses it to |
| --- | --- |
| `change-the-api` | Add or change a route end to end: migration, route, test, schema, typed client, browser test. |
| `ship-a-change` | Take a change from a branch to production: checks, pull request, merge, the look at Logfire. |
| `write-an-issue` | Write a task down so that another session can take it with no other context. |
| `take-the-next-issue` | Pick the next approved issue from the queue and take it to a merged pull request. |
| `look-at-production` | Ask Logfire what production is doing. |
| `fastapi`, `typer`, `logfire-instrumentation` | Follow each library's own advice. These are links to the skills the libraries ship, so they match the versions the project has installed. |

## Hand out work for later: issues

Not every task starts now. Ask the agent to write one down as a GitHub issue:

> Write an issue for the search by name.

The session that takes the issue has seen none of your conversation, so the issue carries
everything it needs. Two parts matter most to you:

- **Level**: how capable a model the task needs.
- **Done when**: what will be true when it is finished, in lines a test can check.

??? example "What an issue looks like"

    ```markdown
    ### Level

    standard: a new route and its screen, both covered by the skills.

    ### Why

    People know a stop by its name, not by its number. Today they have to scroll the whole list.

    ### What to do

    A `q` parameter on `GET /api/stops` that filters by name, and a search box above the list.
    Follow the existing list in `frontend/src/stops/StopList.tsx`.

    ### Rules to keep

    Plain SQL with `$1` parameters. The list keeps its order.

    ### Done when

    - `GET /api/stops?q=plaza` returns only the stops whose name contains "plaza", ignoring case.
    - Typing in the search box filters the list without reloading the page.
    - An empty search shows every stop.

    ### Out of scope

    Search by address or by line.
    ```

### The three levels

| Level | What it is | Model to use |
| --- | --- | --- |
| `light` | A small, well-specified change that follows an existing pattern. | A mid-tier model. |
| `standard` | A feature across the API and a screen, or logic with real edge cases. | A high-tier model. |
| `demanding` | A decision that is expensive to get wrong: security, a new data model, a cross-cutting change. | The most capable model. You review its plan before any code. |

The same checks guard every level. That is what makes a lighter model safe to use.

### The life of an issue

```mermaid
flowchart TD
    idea["Idea<br/>a new issue, not approved yet"]
    approved["Approved<br/>label approved, listed in the Queue"]
    progress["In progress<br/>one session, one branch"]
    pr["Pull request<br/>the CI runs the checks"]
    done["Done<br/>merged, deployed, confirmed in production"]
    parked["Parked<br/>label parked, with a note on the issue"]
    idea -- "you read Done when and approve" --> approved
    approved -- "a session takes it" --> progress
    progress --> pr
    pr -- "it merges itself" --> done
    progress -. "the session has to stop" .-> parked
    parked -. "you answer and take parked off" .-> approved
```

Your side takes four steps:

1. **Read "Done when"** of each issue. It is what you will get.
2. **Approve** the ones you want: add the label `approved`, and list them in the pinned "Queue"
   issue, in the order you want. Without the label, an issue is an idea that no session takes.
3. **Start a session** with a model that matches the level and say "take the next approved
   issue". One session per issue. For a `demanding` issue say "plan issue 12" first, and read
   the plan before the code.
4. **Look at the result.** The pull request ends with "How to see it". A session that could not
   finish says on the issue what it tried and labels it `parked`: answer there, then take
   `parked` off.

Prepare the repository once, with the GitHub CLI signed in:

```bash
make github-setup
```

It creates what is missing and changes nothing that exists:

| It creates | What it means |
| --- | --- |
| `level:light`, `level:standard`, `level:demanding` | How much model the issue needs. |
| `approved` | You approved it: an agent takes it without asking. |
| `parked` | Not now, or a session stopped on it. |
| `queue`, and the pinned "Queue" issue | The order in which approved issues are taken. |

### Keep the queue moving while you are away

The template ships no orchestrator. Two ways to work through the queue, both with one prompt,
"use the take-the-next-issue skill":

- **A cloud or background session per issue**, started by hand.
- **A scheduled session**: your agent's scheduler runs the same prompt every few hours, with the
  levels it may take.

Run one at a time. Two sessions that both add a migration or change the API collide, and every
merge is a deploy you want to tell apart. To stop, turn the schedule off, or take `approved` off
the issues: a session that finds nothing approved ends without doing anything.

The generated project's README, under "Handing work to agents", has this in full.

## What the agent decides, and what it asks

Every session starts from zero, so the project's `AGENTS.md` writes the agreement down.

| It decides alone | It asks you first | It stops and reports |
| --- | --- | --- |
| The implementation, the names and the layout, within the conventions. | A migration that drops or rewrites data. | After three real attempts at the same failing check. |
| The tests. | A new cloud service, or anything that costs money. | When the task turns out harder than its level. |
| Migrations that only add. | A change to sign-in, or to who can read or change whose data. | When it needs something from the middle column and you are not there. |
| Merging when the checks pass. | Sending data somewhere it did not go before. | |
| | Installing a release that is less than 7 days old. | |
| | A doubt about the purpose of the task that would be expensive to undo. | |

What it decides alone, it records under "Decisions made" in the pull request, so you can
disagree afterwards. When it stops, it pushes the branch, writes on the issue what it tried and
what fails, and labels the issue `parked`. An unfinished branch with that note is a good result.

## From a cloud session

An agent can also work from a session that runs in the cloud instead of on your computer. You
start a task from a phone and come back to a pull request.

A cloud machine is not your computer. The project prepares it by itself: when the session
starts, `scripts/cloud-setup.sh` runs and prints one line with the result. On your computer the
script does nothing.

| | On your computer | In a cloud session |
| --- | --- | --- |
| **PostgreSQL** | PostgreSQL 18 in Docker | The machine's own PostgreSQL, started on the same port. An older version, which is fine for the tests. |
| **Browser for the tests** | Playwright downloads its Chromium | The Chrome the machine already has |
| **npm** | Yours | Updated to npm 11, which the project needs |
| **`make setup`** | You run it | The script runs it |
| **Pull requests and issues** | `gh pr`, `gh issue` | The same through `gh api`: the session's GitHub access refuses the others |

`make check` then means the same there as on your computer.

!!! warning "What a cloud session must never be given"

    No database connection string and no deploy token. A session does not need them, and any
    command it runs could read them. To let it see production, give it a read-only Logfire key.

The generated project's README, under "Cloud sessions", has the one-time set-up.

## After merging

Merging into `main` deploys. A task that touches the API is not done at the merge: it is done
when production confirms it.

<div class="flow" markdown>

1. **Merge.** The pull request lands on `main`.
2. **Deploy.** The platform builds and starts the new commit.
3. **Look.** The agent asks Logfire for the commit that is serving.
4. **Confirm.** The new commit is live, with no errors since.

</div>

The API sends a trace of every request to Logfire. The agent reaches Logfire through the MCP
server the project declares, and the `look-at-production` skill tells it what to ask:

1. Is the new commit live, and clean?
2. What is failing?
3. What is slow?
4. What did the browser report?
5. Did the fix work?

Sign in to that server once: `/mcp` in Claude Code, `codex mcp login logfire` in Codex. From a
terminal, `obs status` answers the first question with an exit code:
[Check that it is live](deploy.md#3-check-that-it-is-live).
