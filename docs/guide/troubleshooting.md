# If something fails

Start with `make doctor`: it checks the tools and prints the fix under each failed line.

| Symptom | What to do |
| --- | --- |
| `make doctor` reports a problem | Run the fix it prints under the failed line, then run `make doctor` again. |
| The PostgreSQL port is taken (another project uses 5434) | Generate with another port, such as `--data postgres_port=5544`, or follow the fix `make doctor` prints. |
| After `copier update`, Docker says the name `<slug>-postgres` is already in use | The container predates the shared Compose project. `make doctor` prints the command that removes it; `make setup` then starts a new local database and migrates it. |
| Docker is installed but nothing starts | Open Docker Desktop and wait until it says it is running. |
| uv or npm cannot find a version that exists | The project only installs releases that are at least 7 days old, as a protection against compromised packages. Use a version that is a week old. |
| `obs status --commit <sha>` says the commit is not deployed, and the deploy succeeded | Its message says what production's own `/api/healthz` answered. No commit: `PRODUCTION_URL` in `backend/src/<package>/obs.py` is not where production serves, so write the real address there. The new commit, without traces: `LOGFIRE_TOKEN` is missing on the API's platform. The old commit: the deploy has not arrived, and the platform's deploy log says why. |
| `make check` fails | The summary names the step. `make fmt` fixes formatting and `make types` stale API types; for anything else, the output above the summary says what broke. If you work with an agent, give it the summary. |

!!! tip "Working with an agent?"

    Paste the summary of the failed command into the conversation. Every command ends with one
    line per step and a reliable exit code, so the agent can see what broke and fix it.
