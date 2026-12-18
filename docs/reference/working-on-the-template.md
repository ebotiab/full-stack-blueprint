# Working on the template

For people and agents who change the template itself. Agents start with
[AGENTS.md](https://github.com/ebotiab/full-stack-blueprint/blob/main/AGENTS.md), which has the
rules in full.

## Layout

| Where | What it holds |
| --- | --- |
| `copier.yml` | The questions. Every one has a default, so generating never needs a prompt. |
| `template/` | The generated project. Files ending in `.jinja` are rendered with the answers. A name such as `{% if with_frontend %}frontend{% endif %}` makes a file or a folder conditional. |
| `includes/readme/` | The sections of a project's documentation, shared by its README and its documentation site. |
| `scripts/` | The checks below. |
| `docs/`, `zensical.toml` | This site. |

## Checks

A change to the template is checked by generating projects from it. Each script generates from
the working tree, uncommitted changes included:

| Script | What it checks | Run it when you change |
| --- | --- | --- |
| `scripts/check-combination.sh <dir> [--data …]` | Generates a project and runs its own `make setup` and `make check`. | Anything in `template/`. At least the defaults, plus the combinations you touch. |
| `scripts/check-update.sh <dir>` | `copier update` applies a template change cleanly, next to what a project added. | The layout of files, or the places that belong to a project. |
| `scripts/check-name-lengths.sh <dir>` | ruff passes for every package-name length, 1 to 58. | A Python line that contains an answer. |
| `python3 scripts/check-commit-style.py` | Both commit styles, saved answers, and updates from before the option. | Commit guidance, or the `commit_style` question. |
| `scripts/check-github-setup.sh <dir>` | `make github-setup` against a fake `gh`, and the issue form against the `write-an-issue` skill. | Either of those, or `github-setup.sh`. |
| `scripts/check-worktree-databases.sh <dir>` | The database names of git worktrees and the `.env` that `db-up.sh` manages, against a fake `docker`. | `db-up.sh`, `db-name.sh` or the Makefile's database variables. |
| `CLOUD_SESSION=1 scripts/check-combination.sh <dir>` | The path of a cloud session: no Docker, the machine's own PostgreSQL and Chrome. | `cloud-setup.sh`, or the branches of `db-up.sh` and `doctor.sh` without Docker. |

`<dir>` is a folder that does not exist yet, such as `/tmp/fsb-a`. The first three take a few
minutes each: run them once, at the end, in the background.

Use an isolated Linux runner for `CLOUD_SESSION=1`. Supply PostgreSQL server tools and an
installed browser when selected. The hook can create a private cluster in temporary storage
and install npm under the runner's home directory. It preserves system services. The job
also checks that a second setup preserves a stale contract for CI to detect and reports
a missing lock. Only expected setup artifacts are committed before verification. A check that
rewrites tracked files fails the run.

### What the CI runs

`.github/workflows/ci.yml` runs on every pull request and every Monday. The Monday run matters:
a new release of a dependency can break new projects without any commit here.

| Job | What it does |
| --- | --- |
| Nine combinations | Each runs a generated project's `make setup` and `make check`, then runs ty from the repository root as an editor compatibility check. The matrix checks the generated instruction budget and type-checks Railway's configuration against its SDK. |
| Production image | The Python-only agent row builds from a private checkout and runs the API as the image user with networking disabled. It checks startup, health and the anonymous model endpoint. |
| Cloud session | Makes a runner look like a cloud coding session (Docker stopped, an older npm), then runs the generated `scripts/cloud-setup.sh` and `make check`. |
| Every name length | Generates the backend for each package-name length and runs ruff. |
| Update | `copier update` applies cleanly. It also runs the fast checks: skills, file names, worktree databases, commit styles, the GitHub set-up. |
| Workflows | zizmor audits this repository's workflows. |
| Documentation site | `zensical build --strict`. |

## This site

These pages are the Markdown files in `docs/`, built by [Zensical](https://zensical.org).
`zensical.toml` has the menu and the theme. A new page needs an entry under `nav` there.

```bash
uvx zensical@0.1.4 serve            # live reload on http://localhost:8000
uvx zensical@0.1.4 build --strict   # what the CI runs: fails on a broken link
```

`.github/workflows/docs.yml` publishes the site to GitHub Pages on every push to `main` that
changes it.

### How these pages are written

The reader may be new to all of this. Write for them, in one voice:

1. **Talk to the reader.** Say "you", and put the verb early: "Run `make setup`", not "The
   set-up can be run". "You direct, the AI works", not "you direct the work and a
   coding agent writes most of the code".
2. **One idea per sentence.** If a sentence needs a second reading, split it.
3. **What first, why after.** Say what the reader does or gets, then the reason.
4. **Cut what carries nothing.** No "simply", "just", "in order to", "note that". No openers
   that announce what the page is about to say.
5. **Friendly, not loud.** No exclamation marks and no praise for the template ("powerful",
   "seamless", "easy"). Show what happens and let the reader judge.
6. **Explain a word where it first appears**, in a few words, or link to the
   [glossary](../concepts/glossary.md). A new term gets an entry there.
7. **Exact names, always the same.** Commands, files and options in code font, written as the
   reader types them. One word per thing: the *visor*, the *API*, the *coding agent*, a
   *project* (what you generate) and the *template* (what generates it).
8. **Show the shape.** Steps are a numbered list. A comparison is a table. A flow or a
   structure is a diagram. A picture has to explain something: no decoration.
9. **Show the real thing.** Output and screenshots come from a project generated with the
   default names (`My Project`), never from a real one. Draw a diagram from the code, not from
   memory, and check it again when the code changes.

What the site can render: tables, Mermaid diagrams, tabs (`=== "Title"`), admonitions
(`!!! note`), cards (`<div class="grid cards" markdown>`), keys (`++ctrl+c++`) and images. An
image that differs by theme comes in two files, linked with `#only-light` and `#only-dark`; the
class `screenshot` gives it a frame. Images live in `docs/assets/`.

Check every page at a phone's width. A wide Mermaid diagram shrinks there until nobody can read
it, so draw diagrams top to bottom (`flowchart TD`). For a plain sequence, wrap a numbered list
in `<div class="flow" markdown>`: it draws the steps as boxes with arrows, in a row on a wide
screen and stacked on a phone (`docs/stylesheets/extra.css`).

Two pages are also read on GitHub, where generated projects link to them:
`docs/choosing-your-options.md` and `docs/commit-style.md`. Keep them to plain Markdown: tables,
Mermaid and blockquotes, with none of the site-only syntax above.

## Releases

A release is an annotated tag (`vX.Y.Z`) on `main`. `copier update` takes the latest one by
default. Pushing the tag runs two workflows:

| Workflow | What it does |
| --- | --- |
| `release.yml` | Publishes the GitHub Release. Its notes open with the tag's message and list the pull requests merged since the previous version. |
| `update-example.yml` | Runs `scripts/update-example.sh` on a checkout of the [example project](https://github.com/ebotiab/full-stack-blueprint-example) and opens a pull request there. It merges itself when the example's CI passes. |

Write the tag's message for someone who updates a project: one or two sentences on what changes
for them, any new default the project would take, and the `--data` that keeps the old behavior.

### When the example's update stops

The example is more than a generated project: it has a public demo of its own (a chat and a
visitor account), written on top of the files the template generates. Most releases still update
it with nobody involved. When a release rewrites lines the demo also changed, `copier update`
leaves conflicts, and choosing between the two versions takes a person. The run of
`update-example.yml` then fails, its annotation names the files, and the example stays on its
previous version until someone does this:

1. Clone the example and run `scripts/update-example.sh <the clone> vX.Y.Z` from this
   repository. It stops at the same conflicts, lists the files and leaves them in the clone.
2. In each file, keep the template's new lines and put the demo's code back on them.
3. Regenerate what the script did not reach, in the clone: `(cd backend && uv sync)`,
   `(cd frontend && npm install)` and `make types`.
4. Run `make check`, then open a pull request in the example's repository, titled as the
   workflow titles its own: `⬆️ Update from full-stack-blueprint vX.Y.Z`.

To make the next stop less likely, move what belongs to the demo alone out of the template's
files while you resolve: into a file the template does not generate, or into one of the
[places an update never touches](../guide/update.md#what-is-yours-and-what-is-the-templates) (`project.mk` and the lines between the
markers of `AGENTS.md` and `README.md`). A template file that only imports the demo's code can
conflict on one line.

## Defaults and versions that will change

See [Options and defaults](options.md#defaults-and-versions-that-will-change).
