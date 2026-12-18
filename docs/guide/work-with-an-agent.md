# Work with a coding agent

You choose the outcome, the permissions and the evidence you want to see. An agent can
implement, test, document and review a change from that brief.
[Developing with coding agents](../concepts/coding-agents.md) explains the design.

## Your first change

Open the repository in Claude Code or Codex. For a service with PostgreSQL, try this request.

> List bus stops within a radius of a point. Sort by distance. Reject invalid coordinates and
> negative radii. Include a migration, synthetic fixtures and a test at the boundary. Run the
> checks and show me the diff. Keep the work local.

1. The agent reads `AGENTS.md`, runs `make context` and consults the backend guide and
   `change-the-api` skill.
2. It implements a small change, tests both success and failure and regenerates the contract
   with `make types`. During development `make check-python` gives feedback without external
   services. Run database tests for the SQL.
3. It runs `make check`, reviews the diff and returns evidence for each requested behavior.
   It reports any checks it could not run.
4. If you grant publication rights, the agent can open a pull request. Merging may deploy to
   production and needs its own permission. You can give standing permission for a defined
   class of changes. Require independent review for sensitive changes.
5. After an authorized deployment, verify the live revision and behavior with read-only access.
   See [After merging](#after-merging).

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

The template checks the size of the initial instructions. Detailed examples live in
`.agents/guides/` so sessions can fetch only what they need. The generated project's
`make check` validates the guides, skills, shared instructions and Codex’s default 32 KiB limit.
Inspect hooks, linked skills and MCP configuration before trusting a checkout.
[Measured examples](../reference/engineering-review.md#measured-instruction-footprint)
show how much context the split saves.

The skills a project starts with:

| Skill | The agent uses it to |
| --- | --- |
| `change-the-api` | Add or change a route end to end: migration, route, test, schema, typed client, browser test. |
| `ship-a-change` | Check a change, publish or merge within the agreed permissions and verify an authorized deployment. |
| `write-an-issue` | Write a task down so that another session can take it with no other context. |
| `take-the-next-issue` | Select one approved issue under a single coordinator. |
| `continue-work` | Resume a goal, coordinate independent changes and leave a checkpoint for the next session. |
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

Run the same checks at every level. Reassess the risk as the scope becomes clearer.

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
    pr -- "authorized merge and verification" --> done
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
| `approved` | The owner approved implementation. Publishing and merging have separate permissions. |
| `parked` | Not now, or a session stopped on it. |
| `queue`, and the pinned "Queue" issue | The order in which approved issues are taken. |

### Keep the queue moving while you are away

Use one coordinator to select approved issues. A scheduler, a project-level assistant or a
human can do this. Two readers can take the same issue before either leaves a comment. A
GitHub label alone cannot prevent that race. Disable the schedule to stop new work.

For a longer goal, give the coordinator a brief like this.

> Finish issue 42 within two hours. Use the existing database and synthetic data. You may open
> a PR. Leave merging and deployment to me. Use `continue-work`. At each milestone record the
> branch, tested commit, remaining criteria, checks and next action in that PR. Stop at the
> budget or when the criteria pass.

Route follow-ups to the same owner. If parallel work is authorized, give independent changes
separate branches and isolated checkouts. Assign a single writer to migrations, dependency
locks and the API contract. Rebase or reconcile with the current base, regenerate from Python
and run the full suite on the combined change. A second session needs access to the branch or
patch and the latest checkpoint. Local, unpushed edits never travel with a chat summary.

Keep lasting decisions in `notes/`. You can open that folder as an Obsidian vault.
[Agent memory and long tasks](../reference/engineering-review.md#agent-memory-and-long-tasks)
explains how this works across providers and machines.

## What the agent decides, and what it asks

`AGENTS.md` records the default agreement. Permissions already granted within scope still apply.

| It decides alone | It asks you first | It stops and reports |
| --- | --- | --- |
| The implementation, the names and the layout, within the conventions. | A migration that drops or rewrites data. | After three real attempts at the same failing check. |
| The tests. | A new cloud service, or anything that costs money. | When the task turns out harder than its level. |
| Migrations that only add. | A change to sign-in, or to who can read or change whose data. | When it needs something from the middle column and you are not there. |
| Choosing focused checks during development. | Publishing, merging, deploying or sending data to a new destination. | When the time or cost limit is reached. |
| | Installing a release that is less than 7 days old. | |
| | A doubt about the purpose of the task that would be expensive to undo. | |

Record meaningful choices in the response or pull request. A blocked session leaves a
checkpoint with the next safe action. If authorized, it updates the issue and marks it `parked`.

## From a cloud session

In a trusted checkout, the Claude Code remote hook runs `scripts/cloud-setup.sh`. On a local
session it does nothing. For Codex or another cloud environment, set this as the setup step.

```bash
bash scripts/cloud-setup.sh --force
```

A failed setup exits nonzero with `--force`. The Claude hook leaves the session available to
diagnose the failure. Inspect its result before running checks.

| Requirement | Cloud behavior |
| --- | --- |
| Bash, Git, Make and uv | A new project runs `make setup`. An existing checkout with locks uses `UV_LOCKED=1 make bootstrap` and preserves generated contracts. |
| PostgreSQL when selected | Use Docker or provide PostgreSQL server tools on an isolated Linux runner. The script can start a private loopback cluster with disposable data. Reserve the port per environment. |
| Browser client when selected | Provide Node, npm and Chrome. An old npm gets a user-local fallback. Persist the reported `PATH` and `E2E_CHROME_PATH` for later commands. |
| Remote operations | Give only the GitHub permissions needed for the assigned work. A local change needs none. Review credentials and environment protection independently of the prompt. |

Run `make check` in the resulting environment. Keep production database URLs and deploy keys
out of coding sessions. For deployment verification, grant read-only telemetry access only
when required. The generated README covers the one-time setup.

## After merging

With continuous deployment configured, merging into `main` triggers a deployment.
Verify the serving commit before reporting that a release succeeded.

<div class="flow" markdown>

1. **Merge.** The pull request lands on `main`.
2. **Deploy.** The platform builds and starts the new commit.
3. **Look.** The agent asks Logfire for the commit that is serving.
4. **Confirm.** The new commit is live, with no errors since.

</div>

When configured, the API reports request traces to Logfire. The agent reaches Logfire through the MCP
server the project declares, and the `look-at-production` skill tells it what to ask:

1. Is the new commit live, and clean?
2. What is failing?
3. What is slow?
4. What did the browser report?
5. Did the fix work?

Sign in to that server once: `/mcp` in Claude Code, `codex mcp login logfire` in Codex. From a
terminal, `obs status` answers the first question with an exit code:
[Check that it is live](deploy.md#3-check-that-it-is-live).
