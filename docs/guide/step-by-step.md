# Create your project, step by step

From an empty computer to a project that runs on it, lives in its own GitHub repository and
passes all its checks.

The first time takes about half an hour, mostly installing tools. You need no cloud account
until you deploy.

<div class="flow" markdown>

1. **Install** the tools.
2. **Decide** your answers.
3. **Generate** the project.
4. **Put it** on GitHub.
5. **Check** everything.
6. **Run** it.

</div>

## 1. Install the tools (once per computer)

| Tool | What it does | How to install | Needed for |
| --- | --- | --- | --- |
| **git** and **make** | Keeps your code's history; runs the project's tasks | macOS: `xcode-select --install`<br>Ubuntu/Debian: `sudo apt install git make` | every project |
| **uv** 0.13+ recommended | Runs Python and installs its packages. Use a release that can find or download stable Python 3.15 | `curl -LsSf https://astral.sh/uv/install.sh \| sh`<br>or `brew install uv` | every project |
| **Copier** 9.8+ | Generates the project from this template | `uv tool install copier` | every project |
| **Node 26 LTS** (npm 11.10+) | Runs the visor's tools | [nodejs.org](https://nodejs.org), `brew install node@26` or `nvm install 26` | the visor |
| **Docker Desktop** | Runs the local PostgreSQL; start it once after installing | [docs.docker.com/get-docker](https://docs.docker.com/get-docker/) | the database |
| **GitHub CLI** | Creates the repository from the terminal | `brew install gh` or [cli.github.com](https://cli.github.com), then `gh auth login` | optional |
| **A coding agent** | Writes code with you | [Claude Code](https://claude.com/claude-code), [Codex](https://developers.openai.com/codex/quickstart/), Cursor… | recommended |

!!! note "On Windows"

    Install [WSL 2](https://learn.microsoft.com/windows/wsl/install) with Ubuntu, turn on Docker
    Desktop's WSL 2 integration and run every command of this guide inside Ubuntu: the `Makefile`
    and the scripts need bash.

Check that everything is in place. Each of these prints a version or a status, not an error:

```bash
git --version
uv --version
copier --version
node --version
docker info
```

Not sure what a tool is for? [Why these tools](../concepts/why-these-tools.md) explains each one
in a paragraph.

## 2. Decide your answers

The template asks about twenty questions. Every one has a default, and most defaults are fine
([see them all](../reference/options.md)). These are worth a thought:

| Question | Example | What it decides |
| --- | --- | --- |
| `project_name` | `Bus Stops` | The readable name. The short names come from it: `bus-stops` for the repository and commands, `bus_stops` for the Python package. |
| `github_repo` | `your-user/bus-stops` | The repository you create in step 4. It does not need to exist yet. |
| `with_frontend`, `with_database` | `true` | Keep both unless you want an API without a visor or without PostgreSQL. |
| `auth`, `email`, `jobs` | `none` | Sign-in (`sessions`: your own accounts; `oidc`: an identity provider), outgoing email (`smtp`) and background jobs (`postgres`). |
| `api_deploy` | `render` | Where the API runs in production. |
| `visor` | `app` | What the visor starts as. `page`, the default, is one page. `app` is a start for several screens, each with its own address. |
| `interface_language` | `es` | The visor's language: the language of the page and how dates are written. Its texts stay in one file for you to translate. |
| `logfire_region` | `eu` | The region of your Logfire account, `eu` or `us`. An account stays in the region where it signed up, so answer with the one you have. |

!!! tip "Not sure which answers fit your project?"

    [Choosing your options](../choosing-your-options.md) has recipes by kind of project
    (internal tool, SaaS, API for scripts…), a decision tree and, for each option, when it pays
    off and when to skip it.

No answer is final. [Update a project](update.md#change-an-answer) shows how to change one later.

## 3. Generate the project

From the folder where you keep your projects:

=== "Answering the questions"

    ```bash
    copier copy gh:ebotiab/full-stack-blueprint bus-stops
    ```

    Copier asks each question and shows its default. Press Enter to keep it.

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

The project is now a folder, `bus-stops/`. [What's inside](../reference/whats-inside.md) is the
map of it.

## 4. Put it in git and on GitHub

!!! tip "The email your commits publish"

    Every commit carries its author's email address. A push to a public repository publishes
    it for good.

    To keep a personal address out, use GitHub's noreply address (Settings → Emails:
    `<id>+<user>@users.noreply.github.com`). Set it for this project right after `git init`,
    before the first commit: `git config user.email <address>`.

    An agent that follows the project's skills asks you which address to publish before its
    first push.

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

Each command ends with a summary, one line per step. The first `make check` takes a few
minutes. This is what success looks like:

```text
Summary
  ok    File names unique ignoring case (0s)
  ok    Python format (ruff format) (0s)
  ok    Python lint (ruff check) (0s)
  ok    Python types (ty) (0s)
  ok    Workflows (zizmor) (2s)
  ok    OpenAPI schema up to date (backend/openapi.json) (2s)
  ok    Python tests (pytest + PostgreSQL) (4s)
  ok    Agent instructions and skills (AGENTS.md, .agents/skills) (0s)
  ok    Visor format (oxfmt) (1s)
  ok    Visor lint (oxlint) (2s)
  ok    Visor types (tsc) (1s)
  ok    API types up to date (frontend/src/api/schema.d.ts) (2s)
  ok    Visor unit tests (Vitest) (3s)
  ok    Visor build (vite build) (1s)
  ok    Visor browser tests (Playwright) (5s)
All 15 steps passed.
```

[What `make check` runs](../concepts/contracts.md#what-make-check-runs) says what each step
catches. If a line says `FAIL`, [If something fails](troubleshooting.md#checking) says what to
do.

Then save what `make setup` generated: the lockfiles, the API's schema and the visor's types.

```bash
git add -A && git commit -m "🔧 Lock dependencies and generate API types" && git push
```

## 6. Run it

```bash
make dev
```

| What | Where |
| --- | --- |
| The visor | <http://localhost:5173> |
| The API | <http://localhost:8000/api>, for example <http://localhost:8000/api/healthz> |
| The API's interactive docs | <http://localhost:8000/docs> |

The visor shows one message, read from PostgreSQL through the API:

<figure markdown>
  ![The visor of a new project: the project's name and one message from the database](../assets/visor-light.png#only-light){ .screenshot width="640" }
  ![The visor of a new project: the project's name and one message from the database](../assets/visor-dark.png#only-dark){ .screenshot width="640" }
  <figcaption>The visor, at <code>localhost:5173</code>. Here the project is called My Project.</figcaption>
</figure>

The API documents itself. Every route you add appears here, and you can try it from the page:

<figure markdown>
  ![The API's interactive documentation, with the routes /api/healthz and /api/messages](../assets/api-docs.png){ .screenshot width="640" }
  <figcaption>The API's docs, at <code>localhost:8000/docs</code>.</figcaption>
</figure>

++ctrl+c++ stops everything.

## Next

You have a working project.

- [Work with a coding agent](work-with-an-agent.md) to build what you have in mind.
- [Deploy](deploy.md), when you are ready.
- [If something fails](troubleshooting.md), when a step did not end well.
