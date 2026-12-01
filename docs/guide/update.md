# Update a project

A generated project keeps a link to the template. When the template improves, you can bring the
improvements into your project, and you can also change an answer you gave when you generated it.

## How it works

Copier remembers your answers in the project's `.copier-answers.yml`, together with the version of
the template the project came from (`_commit`). An update compares that version with the new one
and applies the difference to your project, keeping the changes you made.

## Take the template's improvements

First read the [release notes](https://github.com/ebotiab/full-stack-blueprint/releases) from
your project's version to the latest: they say what changes, including any new default the
project would take and the `--data` that keeps the old behavior. Then:

```bash
cd my-project
git status                                # must be clean
copier update --defaults                  # latest tagged release of the template
make setup && make check
```

To take the template's latest commit instead of its latest release, use
`copier update --defaults --vcs-ref=HEAD`.

Copier merges the template's changes with yours. Where both changed the same lines it leaves
conflict markers in the file (`<<<<<<<` and `>>>>>>>`): edit the file to keep what you want, then
run `make check`.

## What is yours and what is the template's

Three files of a project are written by the template and also the first place where a project
wants to say something of its own: its make targets, its instructions for coding agents and its
introduction. Each has a place that belongs to the project alone, so that what you write there
never meets a conflict:

| Yours | Where | How the template keeps away |
| --- | --- | --- |
| Make targets, variables and extra steps of `make check` | `project.mk` | The template creates the file once and never writes it again. The `Makefile` includes it, and `make help` lists its targets. |
| Instructions for coding agents | In `AGENTS.md`, between the lines `<!-- project:start -->` and `<!-- project:end -->` (the section "This project") | The template never changes the lines between the two markers. The section says that it wins over the rest of the file, so a project can state its own layout or conventions there. |
| The project's introduction | In `README.md`, between the same two markers, under the title | The same. |

Every file you add is yours too: routes, migrations, tests, screens, skills, pages of the
documentation.

The rest of those three files stays the template's, and that is what makes updates worth taking:
the commands, the conventions and the deploy steps of your project improve when the template's
do. You can still edit the template's text, the `Makefile`, `scripts/`, `.github/` or a skill the
template shipped; an update then asks you to resolve a conflict whenever it changes the same
lines, so prefer the three places above. The code in `backend/src/` and `frontend/src/` is
shared: your project grows from it, and an update merges the template's changes into yours.

!!! note "A project generated before these places existed"

    Its first update adds `project.mk`, the include in the `Makefile` and the two sections. What
    you had already written in those files stays: Copier merges it, and leaves a conflict only
    where the template's new lines land next to yours (for example, an introduction written right
    under the README's title). Afterwards, move your make targets to `project.mk` and your own
    text between the markers, and later updates leave them alone.

## Change an answer

Changing an answer is also an update:

```bash
copier update --defaults --data api_deploy=railway
copier update --defaults --data auth=sessions --data email=smtp
```

[Changing your mind](../choosing-your-options.md#changing-your-mind) explains what happens when
you turn an option on or off in a project that already has data.

!!! note "A question your project never answered"

    When the template gains a new question, a project generated before it takes the new default
    on its next update. The release notes name each one and the `--data` that keeps the old
    behavior. For commit messages, a missing answer takes `gitmoji`; pass
    `--data commit_style=plain` to keep plain messages.
