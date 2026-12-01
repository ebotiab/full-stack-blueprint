# Create your project, step by step

From an empty computer to a project that runs on your machine, lives in its own GitHub repository
and passes all its checks. The first time takes about half an hour, mostly installing tools. You
need no cloud account until you deploy.

```mermaid
flowchart LR
    tools["1 · Tools"] --> answers["2 · Answers"] --> generate["3 · Generate"]
    generate --> git["4 · GitHub"] --> check["5 · Check"] --> run["6 · Run"]
```

## 1. Install the tools (once per computer)

| Tool | What it does | How to install | Needed for |
| --- | --- | --- | --- |
| **git** and **make** | Keeps your code's history; runs the project's tasks | macOS: `xcode-select --install`<br>Ubuntu/Debian: `sudo apt install git make` | every project |
| **uv** 0.9.17+ | Runs Python and installs its packages; it downloads the right Python by itself | `curl -LsSf https://astral.sh/uv/install.sh \| sh`<br>or `brew install uv` | every project |
| **Copier** 9.8+ | Generates the project from this template | `uv tool install copier` | every project |
| **Node 26 LTS** (npm 11.10+) | Runs the visor's tools | [nodejs.org](https://nodejs.org), `brew install node@26` or `nvm install 26` | the visor |
| **Docker Desktop** | Runs the local PostgreSQL; start it once after installing | [docs.docker.com/get-docker](https://docs.docker.com/get-docker/) | the database |
| **GitHub CLI** | Creates the repository from the terminal | `brew install gh` or [cli.github.com](https://cli.github.com), then `gh auth login` | optional |
| **A coding agent** | Writes code with you | [Claude Code](https://claude.com/claude-code), [Codex](https://developers.openai.com/codex/quickstart/), Cursor… | recommended |

!!! note "On Windows"

    Install [WSL 2](https://learn.microsoft.com/windows/wsl/install) with Ubuntu, turn on Docker
    Desktop's WSL 2 integration and run every command of this guide inside Ubuntu: the `Makefile`
    and the scripts need bash.

To see that everything is in place, each of these should print a version or a status, not an
error:

```bash
git --version
uv --version
copier --version
node --version
docker info
```

Not sure what one of these tools is for? [Why these tools](../concepts/why-these-tools.md)
explains each in a paragraph.

## 2. Decide your answers

The template asks a few questions, and every one has a default
([see them all](../reference/options.md)). These are worth a thought:

| Question | Example | What it decides |
| --- | --- | --- |
| `project_name` | `Bus Stops` | The readable name. The short names come from it: `bus-stops` for the repository and commands, `bus_stops` for the Python package. |
| `github_repo` | `your-user/bus-stops` | The repository you create in step 4. It does not need to exist yet. |
| `with_frontend`, `with_database` | `true` | Keep both unless you want an API without a visor or without PostgreSQL. |
| `auth`, `email`, `jobs` | `none` | Sign-in (`sessions`: your own accounts; `oidc`: an identity provider), outgoing email (`smtp`) and background jobs (`postgres`). |
| `api_deploy` | `render` | Where the API runs in production. |
| `logfire_region` | `eu` | The region of your Logfire account, `eu` or `us`. An account stays in the region where it signed up, so answer with the one you have. |

!!! tip "Not sure which answers fit your project?"

    [Choosing your options](../choosing-your-options.md) has recipes by kind of project
    (internal tool, SaaS, API for scripts…), a decision tree and, for each option, when it pays
    off and when to skip it.

You can change an answer later: see [Update a project](update.md).

## 3. Generate the project

From the folder where you keep your projects:

=== "Answering the questions"

    ```bash
    copier copy gh:ebotiab/full-stack-blueprint bus-stops
    ```

    Copier asks each question with its default: press Enter to keep it.

=== "Without questions (what agents do)"

    Take the defaults and override what you need:

    ```bash
    copier copy --defaults \
      --data project_name="Bus Stops" \
      --data github_repo=your-user/bus-stops \
      gh:ebotiab/full-stack-blueprint bus-stops
    ```

    Or put the answers in a file:

    ```bash
    copier copy --defaults --data-file answers.yml gh:ebotiab/full-stack-blueprint bus-stops
    ```

    Nothing runs while the project is generated, so Copier's `--trust` flag is never needed.

## 4. Put it in git and on GitHub

!!! tip "The email your commits publish"

    Every commit carries its author's email address, and a push to a public repository publishes
    it for good. To keep a personal address out of it, use GitHub's noreply address (Settings →
    Emails: `<id>+<user>@users.noreply.github.com`) for this project, before the first commit:
    `git config user.email <address>` right after `git init`. An agent that follows the
    template's skills asks you which address to publish before its first push.

=== "With the GitHub CLI"

    ```bash
    cd bus-stops
    git init -b main
    git add -A
    git commit -m "✨ Generate from full-stack-blueprint"
    gh repo create your-user/bus-stops --private --source . --push
    ```

=== "Without it"

    Create an empty repository at <https://github.com/new> (add no README, `.gitignore` or
    license: the project brings its own files), then:

    ```bash
    cd bus-stops
    git init -b main
    git add -A
    git commit -m "✨ Generate from full-stack-blueprint"
    git remote add origin https://github.com/your-user/bus-stops.git
    git push -u origin main
    ```

## 5. Install and check everything

```bash
make doctor   # checks the tools and says how to fix whatever is missing
make setup    # dependencies, PostgreSQL, migrations, API schema and types
make check    # everything the CI runs: format, lint, types, tests, build, browser tests
```

Each command ends with a summary, one line per step. The first `make check` takes a few minutes;
this is what success looks like:

```text
Summary
  ok    File names unique ignoring case (0s)
  ok    Python format (ruff format) (1s)
  ok    Python lint (ruff check) (0s)
  ok    Workflows (zizmor) (1s)
  ok    Python types (pyright) (2s)
  …
  ok    Visor browser tests (Playwright) (5s)
All 15 steps passed.
```

Then save what `make setup` generated (lockfiles, API schema and types):

```bash
git add -A && git commit -m "🔧 Lock dependencies and generate API types" && git push
```

## 6. Run it

```bash
make dev
```

| What | Where |
| --- | --- |
| The visor | <http://127.0.0.1:5173> |
| The API | <http://127.0.0.1:8000/api> (try <http://127.0.0.1:8000/api/healthz>) |
| Interactive API docs | <http://127.0.0.1:8000/docs> |

++ctrl+c++ stops everything.

## Next

You have a working project. Now [work with a coding agent](work-with-an-agent.md) to build what
you have in mind and, when you are ready, [deploy](deploy.md). If a step failed,
[If something fails](troubleshooting.md) lists the usual causes.
