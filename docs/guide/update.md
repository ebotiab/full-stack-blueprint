# Update a project

A generated project keeps a link to the template. Two things follow:

- When the template improves, you can bring the improvements into your project.
- You can change an answer you gave when you generated it.

Both are the same command, `copier update`.

## How it works

Copier keeps your answers in the project's `.copier-answers.yml`, with the version of the
template the project came from (`_commit`). An update does three things:

<div class="flow" markdown>

1. **Compares** the template then with the template now.
2. **Applies** that difference to your project.
3. **Keeps** your changes, and marks the lines that both changed.

</div>

You run it. Nothing updates a project by itself.

## Upgrade checks for the Python 3.15 template

- Ensure the deployment runtime supports Python 3.15. Let `make setup` rebuild the virtual
  environment and refresh the lock. Commit the new lock, contract and library skill links together.
  A saved `type_checker=pyright` still works. Switch with `--data type_checker=ty` if desired.
- Review local `.env` overrides. `make migrate` targets the checkout's local database. Use the
  deployment migration command with a direct or session URL for a hosted database.
- Check existing migration filenames for duplicate numbers before enabling extra features.
  Resolve collisions with your own pending files. Preserve applied SQL and its history.
- Verify authentication before enabling billable model calls. Public access and tracing model
  input and output now require explicit opt-in. Check the new settings in `backend/.env.example`.
- Keep owner rules between the project markers. Review the on-demand guides, cloud bootstrap
  and release permissions with the team before resuming unattended work.

## Take the template's improvements

First read the [release notes](https://github.com/ebotiab/full-stack-blueprint/releases), from
your project's version to the latest. They say what changes, any new default your project would
take, and the `--data` that keeps the old behavior. Then:

```bash
cd my-project
git status                                # must be clean
copier update --defaults                  # the template's latest release
make setup && make check
```

To take the template's latest commit instead of its latest release, add `--vcs-ref=HEAD`.

### Move the Python editor from Pylance to ty

The update keeps a saved `type_checker: pyright` as the required CI check. If the project has no
saved choice and needs Pyright, add `--data type_checker=pyright` to the update. After setup,
commit `backend/uv.lock` with the generated settings. Open the repository root in a trusted
VS Code window, install the recommended extensions and reload the window. Select the interpreter
in `backend/.venv`. Go to Definition on a backend import should now open its source. From
`backend/`, `uv run --locked ty check` reproduces the editor's diagnostics.

If you added your own `[tool.ty]` settings in `backend/pyproject.toml`, move them to `ty.toml`
at the repository root so the CLI and VS Code both read them. Drop the `tool.ty.` prefix from
table names and make relative paths start at the repository root.

### When both changed the same lines

Copier merges the template's changes with yours. Where both changed the same lines, it leaves
conflict markers in the file:

```text
<<<<<<< before updating
your lines
=======
the template's lines
>>>>>>> after updating
```

Edit the file to keep what you want, delete the three marker lines, then run `make check`.

## What is yours and what is the template's

Put what is yours in the places that are yours alone. An update never touches them, so it never
conflicts there.

| | Where | On an update |
| --- | --- | --- |
| **Yours alone** | `project.mk`: your make targets, variables and extra steps of `make check`. | Never touched. |
| | In `AGENTS.md`, the lines between `<!-- project:start -->` and `<!-- project:end -->`: your instructions for coding agents. That section wins over the rest of the file. | Never touched. |
| | In `README.md`, the lines between the same two markers, under the title: your introduction. | Never touched. |
| | Every file you add: routes, migrations, tests, screens, skills, pages of the documentation. | Never touched. |
| **The template's** | The rest of `AGENTS.md` and `README.md`, the `Makefile`, `scripts/`, `.github/`, the skills the template shipped, the deploy files. | Brought up to date. An edit of yours here conflicts when the template changes the same lines. |
| **Shared** | The code your project grows from: `backend/src/`, `frontend/src/`, the tests, the dependency lists. | Merged with your changes. |

The template's part is what makes an update worth taking: the commands, the conventions and the
deploy steps of your project improve when the template's do.

The template creates `project.mk` once and never writes it again. The `Makefile` includes it,
and `make help` lists its targets with the others.

!!! note "A project generated before these places existed"

    Its first update adds `project.mk`, the include in the `Makefile` and the two sections. What
    you had already written in those files stays: Copier merges it. A conflict appears only
    where the template's new lines land next to yours, such as an introduction written right
    under the README's title. Afterwards, move your make targets to `project.mk` and your own
    text between the markers. Later updates leave them alone.

## Change an answer

Changing an answer is also an update:

```bash
copier update --defaults --data api_deploy=railway
copier update --defaults --data auth=sessions --data email=smtp
```

Then `make setup && make check`, as after any update.

Turning an option on adds its files. Turning one off removes them, but not the tables its
migrations created. [Changing your mind](../choosing-your-options.md#changing-your-mind) explains
what to do in a project that already has data.

!!! note "A question your project never answered"

    When the template gains a new question, a project generated before it takes the new default
    on its next update. The release notes name each one and the `--data` that keeps the old
    behavior. For commit messages, a missing answer takes `gitmoji`: pass
    `--data commit_style=plain` to keep plain messages.
