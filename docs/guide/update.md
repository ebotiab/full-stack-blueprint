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
