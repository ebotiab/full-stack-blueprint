# If something fails

Two habits solve most problems:

1. **Run `make doctor`.** It checks the tools and prints the fix under each line that failed.
2. **Read the summary.** `make setup`, `make check` and `make test` end with one line per step.
   The line that says `FAIL` names what broke, and the output above it says why.

!!! tip "Working with an agent?"

    Paste the summary into the conversation. Every command ends with a reliable exit code, and
    the ones with several steps end with one line per step. The agent can see what broke and
    fix it.

## What a failure looks like

`make doctor` prints the fix under the problem:

```text
  FAIL  docker is installed but its daemon is not running
        fix: start Docker Desktop (or: sudo systemctl start docker)

1 problem(s) found. Fix them and run `make doctor` again.
```

`make check` keeps going after a failure, then names every step that failed:

```text
Summary
  ok    File names unique ignoring case (0s)
  ok    Python format (ruff format) (0s)
  ok    Python lint (ruff check) (0s)
  ok    Python types (ty) (0s)
  ok    Workflows (zizmor) (0s)
  FAIL  OpenAPI schema up to date (backend/openapi.json) (2s)
  FAIL  Python tests (pytest + PostgreSQL) (3s)
  ok    Agent instructions and skills (AGENTS.md, .agents/skills) (0s)
  …
2 of 15 steps failed.
```

Here a field of the example route was renamed, and nothing else followed.

## Generating the project

| Symptom | What to do |
| --- | --- |
| Copier refuses an answer | Its message says what to change. A package cannot be named like a Python keyword or a standard-library module (`class`, `email`): pass another `--data package_name=…`. Sign-in with own accounts, email and background jobs need the database. |
| Copier says it is too old | The template needs Copier 9.8 or newer: `uv tool upgrade copier`. |

## Setting up and running

| Symptom | What to do |
| --- | --- |
| `make doctor` reports a problem | Run the fix it prints under the failed line, then run `make doctor` again. |
| Docker is installed but nothing starts | Open Docker Desktop and wait until it says it is running. |
| The PostgreSQL port is taken (another project uses 5434) | Move the project to a free port: commit your work, then `copier update --defaults --data postgres_port=5544`. For a new project, pass the same `--data` when you generate it. |
| Docker says the name `<slug>-postgres` is already in use | Check ownership with `make doctor`. For an independent project choose a distinct `COMPOSE_PROJECT_NAME` and free ports or use an isolated runner. Keep other checkouts' containers and volumes intact. |
| uv cannot find stable Python 3.15 | Run `uv python list 3.15`. Update uv to refresh its download catalog or supply a supported 3.15 interpreter. |
| A build behind a trusted TLS proxy fails with `UnknownIssuer` | For the Render or Railway Dockerfile, pass your organization’s approved CA bundle with `docker build --secret id=ca_bundle,src=/path/to/bundle.pem backend`. It is mounted only during installation. Keep TLS verification enabled. |
| uv or npm cannot find a version that exists | The project only installs releases that are at least 7 days old, as a protection against compromised packages. Use a version that is a week old. |
| The browser cannot open `http://127.0.0.1:5173` | Open <http://localhost:5173> instead. On some systems the visor's server listens on `localhost` only. |
| `make dev` says a port is in use | Another program has port 8000 or 5173. Choose others: `make dev API_PORT=8001 WEB_PORT=5174`. |

## Checking

The summary of `make check` names the step. What each one asks for:

| The step that failed | What to do |
| --- | --- |
| Python format, Visor format | `make fmt` rewrites the files. |
| Python lint, Visor lint | The output above the summary lists each problem, with file and line. For Python, `make fmt` fixes what it can. |
| OpenAPI schema up to date, API types up to date | The API changed and the generated files did not follow. Run `make types` and commit the result. |
| Python types, Visor types | The output names the file and the line where two parts no longer fit. After an API change, the visor's lines to fix show up here. |
| Python tests, Visor unit tests, Visor browser tests | The output names the test. Run it alone while you fix it, for example `cd backend && uv run pytest tests/test_api.py -k healthz`. |
| File names unique ignoring case | Two files in one folder differ only in case, such as `DayLine.tsx` and `dayline.ts`. macOS and Windows treat them as one file. Rename one. |
| Agent instructions and skills | A skill link does not resolve, `AGENTS.md`, `CLAUDE.md` or `.claude/skills` is missing, or `AGENTS.md` is longer than Codex reads. Run `make setup` first; the message says what else to do. |
| Workflows (zizmor) | A GitHub Actions workflow has a security problem. The output names the file and the rule. |

Two more that are not steps:

| Symptom | What to do |
| --- | --- |
| A migration "changed after it was applied" | Someone edited a migration that a database already ran. Restore the file and write the change as a new, numbered migration. |
| The checks pass on your computer and fail in the CI | Commit the generated files and the lockfiles: `backend/openapi.json`, `frontend/src/api/schema.d.ts`, `backend/uv.lock`, `frontend/package-lock.json`. |

## Pull requests

| Symptom | What to do |
| --- | --- |
| A pull request does not merge by itself | Check authorization first, then branch protection and auto-merge settings. [Deploy](deploy.md#github) has the two settings. |
| `gh pr merge --auto` answers "clean status" | The CI already passed, so there is nothing to wait for. Merge with `gh pr merge --squash`. |
| Two pull requests collide on a migration number or on `openapi.json` | Take them one at a time. In the second branch, merge `main`, give your migration the next free number and run `make types`. |

## Production

| Symptom | What to do |
| --- | --- |
| `obs status --commit <sha>` says the commit is not deployed, and the deploy succeeded | Its message says what production's own `/api/healthz` answered. **No commit**: `PRODUCTION_URL` in `backend/src/<package>/obs.py` is not where production serves, so write the real address there. **The new commit, without traces**: `LOGFIRE_TOKEN` is missing on the API's platform. **The old commit**: the deploy has not arrived, and the platform's deploy log says why. |
| `obs status` ends with exit code 3 | There is no read token on this computer. [Deploy](deploy.md#logfire) says where it goes. |
| The agent says it cannot see Logfire | It is not signed in to Logfire's MCP server. Sign in once: `/mcp` in Claude Code, `codex mcp login logfire` in Codex. |
| The first request takes about a minute | Render's free plan sleeps after 15 idle minutes. The next requests are fast. |

## A cloud session

| Symptom | What to do |
| --- | --- |
| The session starts with "NOT fully ready" | Read the local log, address the reported cause and rerun `bash scripts/cloud-setup.sh --force`. It exits nonzero on failure. Restore missing lockfiles from the project history after checking the diff. |
| `gh pr` or `gh issue` is refused | Check the allowed actions and credentials. Use the supported GitHub interface only within those permissions. Return a local handoff for a read-only session. |

## Updating

| Symptom | What to do |
| --- | --- |
| `copier update` refuses to start | The project has uncommitted changes. Commit them first. |
| A file has `<<<<<<<` and `>>>>>>>` after an update | The template and you changed the same lines. Edit the file to keep what you want, then run `make check`. |

## Still stuck?

Open an issue in the
[template's repository](https://github.com/ebotiab/full-stack-blueprint/issues) with the summary
of the command that failed.
